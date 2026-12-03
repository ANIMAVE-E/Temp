# Postman

*API Design › API Documentation & Testing*

Source: https://algorithmxlr8.io/api-design/postman

The last two lessons wrote the contract in OpenAPI and published it as docs. Day to day a team needs more. Developers want saved calls they can send again in one click. Testers want to check a whole flow after each change. **Postman** is the app most teams use for both. It keeps requests in shared collections and tests every reply. Its command line runner Newman puts the same checks into CI.

![A team collection with folders and tests sits on top. Environments and auth scripts sit below it. The Collection Runner and Newman in CI sit at the bottom](../images/postman/overview.png)

*One collection serves the team from laptop to CI.*

This lesson covers collections and variables and secrets. Then come inherited auth and scripts that fetch tokens and test replies and chain requests. Then the Collection Runner and Newman in CI and workspaces. A story from Narsapur shows how one admin token hid a broken release and the demo builds a tiny Newman.

---

## 1. Understanding the Words

These words come up the moment a team opens Postman together.

- **Collection:** A named group of saved requests that a team can share and export and run.
- **Folder:** A group inside a collection such as Auth or Batches with its own auth and scripts.
- **Environment:** A named set of variables such as local or staging.
- **Variable:** A name such as `{{baseUrl}}` that Postman swaps for a value when it sends.
- **Pre request script:** JavaScript that runs before a request goes out.
- **Post response script:** JavaScript that runs on the reply. Most people call these tests.
- **Collection Runner:** The app screen that runs a whole collection in order.
- **Newman:** The open source command line runner for collections.

> 💡 **Think of It Like This**
> 
> Think about the chemistry lab manual in a Class 12 school lab. Its chapters list experiments and the steps say to use the burette on your bench. A note at the front says to wear a lab coat for every experiment. The acid cupboard key stays with the lab assistant and never appears in the manual.
> 
> Each experiment ends with what you should see such as a pale pink colour. Experiment 4 uses the strength found in Experiment 3. On exam day every student gets a different unknown salt from a list. A wrong colour never says which step failed.
> 
> **The manual is the collection and its chapters are folders. Your bench is the environment and the cupboard key is a secret. The lab coat rule is inherited auth. A pale pink check is a test and using an earlier result is chaining. The list of salts is a data file and exam day is a Newman run. A wrong colour with no clue about the step is why Postman never replaces tests in code.**

---

## 2. Collections and Folders

A collection is the shared home for every call your API supports. Group its requests in folders by resource.

| Level | What You Set There |
|---|---|
| Collection | Auth and variables and scripts plus a description |
| Folder | Its own auth and scripts for one resource |
| Request | Method and URL and body plus saved example replies |

Scripts run from the outside in with the collection first and then the folder and then the request. Saved example replies show a new joiner success and failure without sending anything. Export the collection as v2.1 JSON and commit it next to the code so CI uses the same copy.

When an OpenAPI file exists import it instead of starting by hand. Postman makes one request per operation with folders from paths or tags and bodies from the schema examples. It also adds a `baseUrl` variable from the servers list. The **Swagger** lesson sent single calls with Try it out while a collection keeps them saved and tested for everyone.

---

## 3. Environments and Variables

A typed URL ties a request to one machine. Write `{{baseUrl}}/batches` and let the chosen environment fill it in.

```json
{
  "name": "staging",
  "values": [
    { "key": "baseUrl", "value": "https://staging-api.lace.example", "type": "default", "enabled": true },
    { "key": "username", "value": "agent.palakollu", "type": "default", "enabled": true },
    { "key": "password", "value": "", "type": "secret", "enabled": true }
  ]
}
```

Variables live in five scopes. When two scopes hold the same name the narrowest one wins.

![Global is shared by every collection. Collection holds a batchId saved by a test. Environment holds baseUrl. Data holds one row of the file. Local lives for one script run](../images/postman/scopes.png)

*Lower rows win when names clash.*

Every variable has two values. The initial value is shared with the team and goes into exports. The current value stays on your machine and is the one Postman sends.

---

## 4. Keeping Secrets Safe

A collection travels. It gets synced and exported and forked and sometimes made public by mistake.

- **Current values only.** Leave the initial value of a password empty and type the real one as the current value.
- **Mark it secret.** The secret type masks the value during a screen share.
- **Or use the vault.** Postman Vault keeps secrets encrypted on your machine as `{{vault:staging-password}}`.
- **Never in a header field.** A token pasted into a saved header goes to everyone.
- **CI secrets stay in CI.** Newman reads them from the CI secret store.

Security researchers keep finding live API keys in public Postman workspaces.

> **Golden Rule**
> 
> A secret belongs in a current value or the vault. If it sits in an initial value or a saved header assume it is already shared.

---

## 5. Auth That Every Request Inherits

Pasting a token into fifty requests means fifty places to fix when it expires. Set auth once at the top instead.

1. On the collection pick **Bearer Token** with the token set to `{{accessToken}}`.
2. Leave requests on **Inherit auth from parent**. A folder can override it for admin calls.
3. Switch the login request to **No Auth** because it is the call that gets the token.

The token is added at send time and never sits in a saved request. The collection can also fetch it with a script that runs before every request.

```js
const token = pm.environment.get("accessToken");
const expiresAt = Number(pm.environment.get("accessTokenExpiresAt") || 0);

if (!token || Date.now() > expiresAt) {
  pm.sendRequest({
    url: pm.environment.get("baseUrl") + "/auth/login",
    method: "POST",
    header: { "Content-Type": "application/json" },
    body: {
      mode: "raw",
      raw: JSON.stringify({
        username: pm.environment.get("username"),
        password: pm.environment.get("password"),
      }),
    },
  }, (err, res) => {
    if (err) {
      console.log(err);
      return;
    }
    pm.environment.set("accessToken", res.json().accessToken);
    pm.environment.set("accessTokenExpiresAt", Date.now() + 14 * 60 * 1000);
  });
}
```

Postman waits for `pm.sendRequest` before it sends the main request. The saved expiry makes the script log in again a minute before a 15 minute token runs out.

---

## 6. Tests and Chained Requests

A post response script turns a request into a check. `pm.test` names a check and `pm.expect` states what must hold.

```js
pm.test("status is 201", () => {
  pm.response.to.have.status(201);
});

const batch = pm.response.json();

pm.test("batch is received with an id", () => {
  pm.expect(batch.batchId).to.be.a("string");
  pm.expect(batch.status).to.equal("received");
});

pm.collectionVariables.set("batchId", batch.batchId);
```

The last line is the chain. The next request asks for `{{baseUrl}}/batches/{{batchId}}` and reads the batch this run made. Login saves the token the same way with `pm.environment.set`.

![Login saves accessToken. Create batch uses the inherited bearer and saves batchId. Get batch reads it. The run stays green or fails and names the test](../images/postman/chain.png)

*Each test hands one value to the next request.*

Good tests check more than the status. They cover each role and the field types a client needs and the shape of error bodies.

---

## 7. The Collection Runner With a Data File

The Collection Runner sends every request in order and marks each test passed or failed. Pick an environment and a data file in CSV or JSON and each row becomes one iteration.

```plaintext
username,makerId,pieces,expectCreate,expectGet
agent.palakollu,M-214,36,201,200
maker.m388,M-388,12,403,404
```

Column names become data variables. The login body uses `{{username}}` and scripts read `pm.variables.get("expectCreate")` for the status each role should receive. Data beats environment so one file tests every role. An admin account passes every check and hides the bugs that other roles hit.

---

## 8. Newman in CI

Clicking Run depends on someone remembering. Newman runs the exported files from a terminal and exits with code 1 when any test fails. That is all CI needs to block a merge.

```bash
npm install -g newman

newman run lace-batches.postman_collection.json \
  -e staging.postman_environment.json \
  -d roles.csv \
  --env-var "password=$LACE_STAGING_PASSWORD" \
  -r cli,junit --reporter-junit-export results/newman.xml
```

`--env-var` brings the password from the CI secret store so the committed environment never holds it. The JUnit file lists each failure on the CI page and `--bail` stops at the first one. The newer Postman CLI runs collections too with `postman collection run`.

![A pull request starts a staging copy. Newman runs with roles.csv. A failure blocks the merge and a clean run allows it with a JUnit report](../images/postman/ci.png)

*CI runs the collection so nobody has to remember.*

Point CI at a staging copy with seeded test users and never at production.

---

## 9. Sharing in Workspaces

A collection helps only if the team can find it. Workspaces decide who sees what.

| Workspace | Who Sees It |
|---|---|
| Personal | Only you |
| Team | People you invite as viewers or editors |
| Partner | Your team plus invited outside companies |
| Public | Anyone on the internet so placeholder keys only |

Editors can fork the main collection and send changes back as a pull request. That keeps one reviewed copy instead of a dozen personal ones. A Postman mock server can also answer from saved examples while the backend is being built.

---

## 10. What Postman Does Not Replace

A green run says the API answered as expected for the cases you sent. It cannot see inside the code.

- **Postman Collections**: Good for exploring and sharing calls and checking whole flows over real HTTP. They need a running server and a failure names the reply and not the function.
- **Tests in the Codebase**: Good for every branch of the logic such as role maps and rounding. They run in milliseconds and change in the same pull request as the code.

> **Golden Rule**
> 
> Postman checks the API from the outside. A passing collection never proves the code is tested.

---

## 11. A Real Story: The Admin Token That Hid a Broken Release

Narsapur is a small town near the Godavari coast in Andhra Pradesh. Women in its villages have made crochet lace at home for more than a century.

An export firm there works with about 2,600 women in 40 villages. Twenty two agents collect pieces each Monday and log every batch on a tablet. Founder Sujatha Penmetsa grew up watching her grandmother crochet and developer Manikanta Kothapalli built the Node API.

The team kept 52 saved requests on four laptops with a staging IP typed into each. Before each release the tester spent about five hours clicking through them with one admin token pasted everywhere.

In October a release split permissions into finer names. The route checked `batches:create` but the agent role still listed `batch:create`. Admin held every permission so every click still passed.

At seven on Monday every agent tablet showed Not allowed. Agents wrote about 1,900 batches on paper slips until a fix shipped at noon. Typing them took two days and 64 had wrong counts.

![Before the fix 52 copies used one admin token and checks took five hours. After it one shared collection checks every role in four minutes](../images/postman/story.png)

*The checks used the one role that could not see the typo.*

Sujatha wanted the release check to cover what agents and makers really send.

> 💡 **Step by Step**
> 
> - Manikanta imported the OpenAPI file into one collection in a team workspace.
> - Environments got a `{{baseUrl}}` and passwords moved to current values or the vault.
> - The collection got bearer auth and a script that logs in when the token is missing or old.
> - Every request got tests and Create batch saved the batchId for Get batch.
> - A `roles.csv` file listed agent and maker and supervisor and admin with the status each expects.
> - Newman ran it against a staging copy on every pull request and a failure blocked the merge.
> - A test in the codebase now checks the role map because Postman only sees replies.

Release checks fell from about five hours to about four minutes. By February Newman had blocked six broken pull requests and the roles file caught one more typo before any agent saw it.

---

## 12. Build a Mini Newman in Node.js

This demo starts a tiny lace batches API on a free port. A small runner reads a trimmed v2.1 collection and fills variables and passes bearer auth down. It runs the test scripts and prints a Newman style summary and then runs again with a two row data file.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const PASSWORD = "demo-only-password";
const RATE_PER_PIECE = 42;
const users = {
  "agent.palakollu": { role: "agent" },
  "maker.m388": { role: "maker", makerId: "M-388" },
};
const grants = { agent: ["batches:create", "batches:read:any"], maker: ["batches:read:own"] };
const can = (user, action) => grants[user.role].includes(action);

const tokens = new Map();
const batches = new Map();
let tokenCount = 0;
let batchCount = 1000;

const send = (res, status, body) => {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  if (req.method === "POST" && req.url === "/auth/login") {
    const user = users[body.username];
    if (!user || body.password !== PASSWORD) return send(res, 401, { error: "bad login" });
    const token = `tok_${++tokenCount}`;
    tokens.set(token, user);
    return send(res, 200, { accessToken: token, role: user.role });
  }
  const user = tokens.get((req.headers.authorization ?? "").replace("Bearer ", ""));
  if (!user) return send(res, 401, { error: "login required" });
  if (req.method === "POST" && req.url === "/batches") {
    if (!can(user, "batches:create")) return send(res, 403, { error: "not allowed" });
    const batch = {
      batchId: `B-${++batchCount}`,
      makerId: body.makerId,
      pieces: body.pieces,
      amount: (body.pieces * RATE_PER_PIECE).toFixed(2),
      status: "received",
    };
    batches.set(batch.batchId, batch);
    return send(res, 201, batch);
  }
  const match = req.url.match(/^\/batches\/([\w-]+)$/);
  if (req.method === "GET" && match) {
    const batch = batches.get(match[1]);
    const visible = batch && (can(user, "batches:read:any") || batch.makerId === user.makerId);
    if (!visible) return send(res, 404, { error: "no such batch" });
    return send(res, 200, batch);
  }
  send(res, 404, { error: "no such route" });
});

const collection = JSON.parse(String.raw`{
  "info": {
    "name": "Lace Batches API",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "auth": { "type": "bearer", "bearer": [{ "key": "token", "value": "{{accessToken}}", "type": "string" }] },
  "variable": [
    { "key": "makerId", "value": "M-214" },
    { "key": "pieces", "value": "36" },
    { "key": "expectCreate", "value": "201" },
    { "key": "expectGet", "value": "200" }
  ],
  "item": [
    {
      "name": "Auth",
      "item": [
        {
          "name": "Log in",
          "request": {
            "auth": { "type": "noauth" },
            "method": "POST",
            "url": { "raw": "{{baseUrl}}/auth/login" },
            "body": { "mode": "raw", "raw": "{\"username\":\"{{username}}\",\"password\":\"{{password}}\"}" }
          },
          "event": [{ "listen": "test", "script": { "exec": [
            "pm.test('status is 200', () => pm.response.to.have.status(200));",
            "const body = pm.response.json();",
            "pm.test('token is saved', () => pm.expect(body.accessToken).to.be.a('string'));",
            "pm.environment.set('accessToken', body.accessToken);"
          ] } }]
        }
      ]
    },
    {
      "name": "Batches",
      "item": [
        {
          "name": "Create batch",
          "request": {
            "method": "POST",
            "url": { "raw": "{{baseUrl}}/batches" },
            "body": { "mode": "raw", "raw": "{\"makerId\":\"{{makerId}}\",\"pieces\":{{pieces}}}" }
          },
          "event": [{ "listen": "test", "script": { "exec": [
            "const expected = Number(pm.variables.get('expectCreate'));",
            "pm.test('create answers ' + expected, () => pm.response.to.have.status(expected));",
            "if (pm.response.code === 201) {",
            "  const batch = pm.response.json();",
            "  pm.test('batchId is saved', () => pm.expect(batch.batchId).to.be.a('string'));",
            "  pm.collectionVariables.set('batchId', batch.batchId);",
            "}"
          ] } }]
        },
        {
          "name": "Get batch",
          "request": {
            "method": "GET",
            "url": { "raw": "{{baseUrl}}/batches/{{batchId}}" }
          },
          "event": [{ "listen": "test", "script": { "exec": [
            "const expected = Number(pm.variables.get('expectGet'));",
            "pm.test('get answers ' + expected, () => pm.response.to.have.status(expected));",
            "if (pm.response.code === 200) {",
            "  const batch = pm.response.json();",
            "  pm.test('batch belongs to the maker', () => pm.expect(batch.makerId).to.equal(pm.variables.get('makerId')));",
            "  pm.test('amount is a number', () => pm.expect(batch.amount).to.be.a('number'));",
            "}"
          ] } }]
        }
      ]
    }
  ]
}`);

const rolesCsv = `username,makerId,pieces,expectCreate,expectGet
agent.palakollu,M-214,36,201,200
maker.m388,M-388,12,403,404`;

const parseCsv = (text) => {
  const [head, ...lines] = text.trim().split("\n").map((l) => l.split(","));
  return lines.map((cells) => Object.fromEntries(head.map((h, i) => [h, cells[i]])));
};

const show = (v) => (typeof v === "string" ? `'${v}'` : JSON.stringify(v));
const expect = (actual) => ({
  to: {
    equal: (want) => {
      if (actual !== want) throw new Error(`expected ${show(actual)} to equal ${show(want)}`);
    },
    be: {
      a: (type) => {
        if (typeof actual !== type) throw new Error(`expected ${show(actual)} to be a ${type}`);
      },
    },
  },
});

const flatten = (items, trail = [], auth = null) =>
  items.flatMap((it) => {
    const inherited = it.auth ?? auth;
    if (it.item) return flatten(it.item, [...trail, it.name], inherited);
    return [{ path: [...trail, it.name].join(" / "), item: it, parentAuth: inherited }];
  });

const run = async (label, environment, dataRows) => {
  const scopes = {
    globals: new Map(),
    collection: new Map(collection.variable.map((v) => [v.key, v.value])),
    environment: new Map(environment.values.map((v) => [v.key, v.value])),
    data: new Map(),
  };
  const lookup = (key) => {
    for (const s of ["data", "environment", "collection", "globals"]) if (scopes[s].has(key)) return scopes[s].get(key);
  };
  const fill = (text) => text.replace(/{{(\w+)}}/g, (whole, key) => lookup(key) ?? whole);
  const requests = flatten(collection.item, [], collection.auth);
  const stats = { iterations: 0, requests: 0, assertions: 0, failed: 0 };
  const failures = [];
  const rows = dataRows ?? [{}];

  console.log(`$ ${label}\n\n${collection.info.name}`);
  for (const [i, row] of rows.entries()) {
    scopes.data = new Map(Object.entries(row));
    stats.iterations++;
    console.log(`\nIteration ${i + 1}/${rows.length}${row.username ? `  username=${row.username}` : ""}`);
    for (const { path, item, parentAuth } of requests) {
      const r = item.request;
      const auth = r.auth ?? parentAuth;
      const headers = { "Content-Type": "application/json" };
      if (auth?.type === "bearer") headers.Authorization = `Bearer ${fill(auth.bearer[0].value)}`;
      const url = fill(r.url.raw);
      const res = await fetch(url, { method: r.method, headers, body: r.body ? fill(r.body.raw) : undefined });
      const json = await res.json();
      stats.requests++;
      console.log(`\n→ ${path}`);
      console.log(`  ${r.method} ${new URL(url).pathname} [${res.status} ${http.STATUS_CODES[res.status]}]`);
      console.log(`  auth ${auth?.type === "bearer" ? (r.auth ? "bearer on this request" : "bearer inherited from parent") : "none"}`);
      const pm = {
        test: (name, fn) => {
          stats.assertions++;
          try {
            fn();
            console.log(`  ✓  ${name}`);
          } catch (err) {
            stats.failed++;
            failures.push({ name, message: err.message, path });
            console.log(`  ${failures.length}. ${name}`);
          }
        },
        expect,
        response: { code: res.status, json: () => json, to: { have: { status: (code) => { if (res.status !== code) throw new Error(`expected response to have status code ${code} but got ${res.status}`); } } } },
        environment: { get: (k) => scopes.environment.get(k), set: (k, v) => scopes.environment.set(k, String(v)) },
        collectionVariables: { get: (k) => scopes.collection.get(k), set: (k, v) => scopes.collection.set(k, String(v)) },
        variables: { get: lookup },
      };
      for (const ev of item.event ?? []) if (ev.listen === "test") new Function("pm", ev.script.exec.join("\n"))(pm);
    }
  }

  const rowsOut = [["iterations", stats.iterations, 0], ["requests", stats.requests, 0], ["assertions", stats.assertions, stats.failed]];
  console.log("\n┌──────────────┬──────────┬────────┐");
  console.log("│              │ executed │ failed │");
  console.log("├──────────────┼──────────┼────────┤");
  for (const [name, done, bad] of rowsOut) console.log(`│ ${name.padStart(12)} │ ${String(done).padStart(8)} │ ${String(bad).padStart(6)} │`);
  console.log("└──────────────┴──────────┴────────┘");
  console.log(`tests passed ${stats.assertions - stats.failed} and failed ${stats.failed}`);
  if (failures.length) {
    console.log("\n  #  failure         detail");
    failures.forEach((f, i) => {
      console.log(`  ${i + 1}. AssertionError  ${f.name}`);
      console.log(`                     ${f.message}`);
      console.log(`                     inside "${f.path}"`);
    });
  }
  console.log(`\nexit code ${failures.length ? 1 : 0}${failures.length ? " so the CI job stops here" : ""}\n`);
};

server.listen(0, async () => {
  const baseUrl = `http://127.0.0.1:${server.address().port}`;
  const staging = {
    name: "staging",
    values: [
      { key: "baseUrl", value: baseUrl },
      { key: "username", value: "agent.palakollu" },
      { key: "password", value: PASSWORD, type: "secret" },
    ],
  };
  await run("newman run lace-batches.postman_collection.json -e staging.postman_environment.json", staging, null);
  await run("newman run lace-batches.postman_collection.json -e staging.postman_environment.json -d roles.csv", staging, parseCsv(rolesCsv));
  server.close();
});
```

Save the file as mini_newman.mjs and run `node mini_newman.mjs` in a terminal.

```plaintext
$ newman run lace-batches.postman_collection.json -e staging.postman_environment.json

Lace Batches API

Iteration 1/1

→ Auth / Log in
  POST /auth/login [200 OK]
  auth none
  ✓  status is 200
  ✓  token is saved

→ Batches / Create batch
  POST /batches [201 Created]
  auth bearer inherited from parent
  ✓  create answers 201
  ✓  batchId is saved

→ Batches / Get batch
  GET /batches/B-1001 [200 OK]
  auth bearer inherited from parent
  ✓  get answers 200
  ✓  batch belongs to the maker
  1. amount is a number

┌──────────────┬──────────┬────────┐
│              │ executed │ failed │
├──────────────┼──────────┼────────┤
│   iterations │        1 │      0 │
│     requests │        3 │      0 │
│   assertions │        7 │      1 │
└──────────────┴──────────┴────────┘
tests passed 6 and failed 1

  #  failure         detail
  1. AssertionError  amount is a number
                     expected '1512.00' to be a number
                     inside "Batches / Get batch"

exit code 1 so the CI job stops here

$ newman run lace-batches.postman_collection.json -e staging.postman_environment.json -d roles.csv

Lace Batches API

Iteration 1/2  username=agent.palakollu

→ Auth / Log in
  POST /auth/login [200 OK]
  auth none
  ✓  status is 200
  ✓  token is saved

→ Batches / Create batch
  POST /batches [201 Created]
  auth bearer inherited from parent
  ✓  create answers 201
  ✓  batchId is saved

→ Batches / Get batch
  GET /batches/B-1002 [200 OK]
  auth bearer inherited from parent
  ✓  get answers 200
  ✓  batch belongs to the maker
  1. amount is a number

Iteration 2/2  username=maker.m388

→ Auth / Log in
  POST /auth/login [200 OK]
  auth none
  ✓  status is 200
  ✓  token is saved

→ Batches / Create batch
  POST /batches [403 Forbidden]
  auth bearer inherited from parent
  ✓  create answers 403

→ Batches / Get batch
  GET /batches/B-1002 [404 Not Found]
  auth bearer inherited from parent
  ✓  get answers 404

┌──────────────┬──────────┬────────┐
│              │ executed │ failed │
├──────────────┼──────────┼────────┤
│   iterations │        2 │      0 │
│     requests │        6 │      0 │
│   assertions │       11 │      1 │
└──────────────┴──────────┴────────┘
tests passed 10 and failed 1

  #  failure         detail
  1. AssertionError  amount is a number
                     expected '1512.00' to be a number
                     inside "Batches / Get batch"

exit code 1 so the CI job stops here
```

Here is what each part of the code does.

1. **The server.** Logs users in and lets agents create batches. Makers read only their own.
2. **collection.** A JSON string in the v2.1 shape with bearer auth on top and No Auth on login.
3. **lookup and fill.** Read the data and environment and collection scopes in that order and swap every `{{name}}`.
4. **flatten.** Walks folders and passes the nearest auth to requests that have none.
5. **pm.** A tiny stand in with test and expect and response and three variable stores.
6. **run.** Loops over rows and requests and prints the summary.

Notice the failing test found a real bug. `toFixed` returns a string so `amount` arrives as '1512.00' and a client that adds to it joins text. In the second run the maker row gets 403 on create and 404 on the agent's batch.

Try these changes yourself.

1. Make amount a number and watch both runs turn green.
2. Rename `batches:create` in the agent grants and see which row catches it.
3. Add a collection pre request event that logs in when `accessToken` is missing and drop the Log in request.

---

## 13. Common Mistakes

These mistakes turn a helpful collection into a risk.

- Real tokens in initial values or saved headers.
- URLs typed into each request instead of `{{baseUrl}}`.
- Checking every request with an admin account.
- Tests that look only for 200 and never at the body.
- The only copy of the collection in one personal workspace.
- Write requests sent to production.
- Reading a green run as proof that the code is tested.

---

## 14. Interview Questions

These come up when interviewers ask how a team checks its API.

| Question | Short Answer |
|---|---|
| What is a Postman collection? | Saved requests in folders with shared auth and variables and scripts. |
| Which variable scope wins? | The narrowest. Local then data then environment then collection then global. |
| Initial value or current value? | Initial is shared with the team. Current stays on your machine so secrets go there or in the vault. |
| How do you chain requests? | A test saves a value from the reply with pm.collectionVariables.set and the next request uses {{batchId}}. |
| How do you avoid pasting tokens everywhere? | Bearer auth on the collection that requests inherit plus a script that fetches the token. |
| How do you run collections in CI? | With Newman or the Postman CLI. A failing test gives a non zero exit code. |
| Can Postman replace tests in code? | No. It sees only replies from a running server and logic needs fast tests in code. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Collections hold requests in folders with shared auth and scripts.
- Environments fill `{{baseUrl}}` and the narrowest scope wins.
- Secrets stay in current values or the vault.
- Requests inherit bearer auth and a script can fetch the token.
- Tests use pm.test and pm.expect and save ids to chain calls.
- The Runner repeats a flow per data row and Newman runs it in CI.

The next lesson **Unit Testing** moves inside the code and checks each function on its own in milliseconds.
