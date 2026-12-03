# Contract Testing

*API Design › API Documentation & Testing*

Source: https://algorithmxlr8.io/api-design/contract-testing

The **Integration Testing** lesson ran one real server end to end. Most real systems have many services owned by different teams. The provider renames a field and its own tests pass. The consumer tests pass too because they use an old fake. Production breaks anyway.

![A provider renames a field and a consumer tests with an old fake so both suites pass and production shows broken text](../images/contract-testing/gap.png)

*Green tests on both sides can still ship a broken release.*

This lesson covers consumer driven contracts and Pact. Then schema checks from OpenAPI and when to skip contract tests. A story from Pochampally and a demo follow.

---

## 1. Understanding the Words

Four terms carry this topic.

- **Provider:** The service that answers requests.
- **Consumer:** Any app or service that calls the provider.
- **Contract or pact:** A file listing the requests a consumer makes and the response fields it reads.
- **Broker:** A shared store where consumers publish pacts and providers fetch them.

> 💡 **Think of It Like This**
> 
> A garland maker supplies ten temples. Each priest gives an order card with the length and the flowers needed. Priests rehearse with a paper garland made from their own card. Before the maker swaps jasmine for roses he checks the new garland against every card.
> 
> **The maker is the provider and each temple is a consumer. The order card is the pact and the paper garland is the mock. Checking every card before a change is provider verification.**

---

## 2. Consumer Driven Contracts

The consumer writes the contract because only it knows what it reads.

![A consumer test runs against a mock and writes a pact to a broker and provider CI replays every pact to allow or block the deploy](../images/contract-testing/flow.png)

*Pacts flow from consumers to the provider build.*

1. The consumer test calls a mock built from the expected interaction. The mock replaces a hand written fake.
2. The run records method and path and status plus the fields actually read. That record is the pact.
3. The pact goes to the broker.
4. Provider CI pulls every pact and replays each request against the real handler.

**Pact** is the best known tool and has libraries for JavaScript and Java and Go and more. The **Pact Broker** stores pacts and shows which versions are safe to deploy together.

> **Golden Rule**
> 
> A provider may add fields freely. It may only remove or rename a field when no pact still reads it.

---

## 3. Schema Checks From OpenAPI

A lighter option checks responses against the spec.

- **Consumer driven pact**
- **OpenAPI schema check**

The spec format was covered in **OpenAPI Specification**. Tools like Schemathesis or Prism replay requests and fail on any drift.

---

## 4. A Real Story: The Missing Weaver

Pochampally in Telangana is famous for ikat silk. A weavers cooperative there sells sarees through a catalogue API used by a mobile app and a reseller portal.

> 💡 **Step by Step**
> 
> - Founder Rukmini Gajam asked for the field `weaverName` to become `artisan`.
> - Catalogue tests and app tests both passed.
> - For a day 1,400 saree pages read by undefined.
> - Developer Mallesh Chintakindi added pacts from both consumers and catalogue CI now verifies them.

---

## 5. A Tiny Pact in Plain JavaScript

Two consumers build pacts against a mock. Then a verifier checks two versions of the catalogue.

The code needs Node.js 18 or newer and uses no packages.

```js
const example = { id: 7, title: "Telia rumal silk", weaverName: "Rukmini Gajam", priceInr: 8400, stock: 3 };

function consumerTest(consumer, use) {
  const used = new Set();
  const body = new Proxy(example, { get: (t, k) => { used.add(k); return t[k]; } });
  const mock = (method, path) =>
    method === "GET" && path === "/sarees/7" ? { status: 200, body } : { status: 404, body: {} };
  console.log(`${consumer} test against mock: ${use(mock)}`);
  const fields = Object.fromEntries([...used].map((k) => [k, typeof example[k]]));
  return { consumer, method: "GET", path: "/sarees/7", status: 200, fields };
}

const sareeApp = (call) => {
  const s = call("GET", "/sarees/7").body;
  return `${s.title} by ${s.weaverName} at Rs ${s.priceInr}`;
};

const resellerPortal = (call) => {
  const s = call("GET", "/sarees/7").body;
  return `item ${s.id} costs Rs ${s.priceInr}`;
};

const providerV1 = (method, path) =>
  method === "GET" && path === "/sarees/7"
    ? { status: 200, body: { id: 7, title: "Telia rumal silk", weaverName: "Rukmini Gajam", priceInr: 8400, stock: 3 } }
    : { status: 404, body: {} };

const providerV2 = (method, path) =>
  method === "GET" && path === "/sarees/7"
    ? { status: 200, body: { id: 7, title: "Telia rumal silk", artisan: "Rukmini Gajam", priceInr: 8400, stock: 3 } }
    : { status: 404, body: {} };

function verify(name, handler, pacts) {
  const problems = [];
  for (const c of pacts) {
    const res = handler(c.method, c.path);
    if (res.status !== c.status) problems.push(`${c.consumer}: expected status ${c.status} got ${res.status}`);
    for (const [field, type] of Object.entries(c.fields)) {
      const actual = res.body[field] === undefined ? "missing" : typeof res.body[field];
      if (actual !== type) problems.push(`${c.consumer} needs ${field} as ${type} but got ${actual}`);
    }
  }
  console.log(`${name}: ${problems.length ? "FAIL" : "PASS"} (${pacts.length} pacts)`);
  for (const p of problems) console.log(`  ${p}`);
}

const pacts = [consumerTest("saree-app", sareeApp), consumerTest("reseller-portal", resellerPortal)];
for (const p of pacts) console.log(`pact ${JSON.stringify(p)}`);
verify("catalogue v1", providerV1, pacts);
verify("catalogue v2", providerV2, pacts);
```

Save the file as contract_testing.mjs and run `node contract_testing.mjs` in a terminal.

```plaintext
saree-app test against mock: Telia rumal silk by Rukmini Gajam at Rs 8400
reseller-portal test against mock: item 7 costs Rs 8400
pact {"consumer":"saree-app","method":"GET","path":"/sarees/7","status":200,"fields":{"title":"string","weaverName":"string","priceInr":"number"}}
pact {"consumer":"reseller-portal","method":"GET","path":"/sarees/7","status":200,"fields":{"id":"number","priceInr":"number"}}
catalogue v1: PASS (2 pacts)
catalogue v2: FAIL (2 pacts)
  saree-app needs weaverName as string but got missing
```

Here is what each part does.

1. **consumerTest** wraps the mock body in a Proxy that records each field the consumer reads.
2. **sareeApp** and **resellerPortal** are the consumers and read different fields.
3. **verify** replays every pact against a provider handler and compares status and field types.
4. **providerV2** renames weaverName so only the app pact fails.

Notice that stock was never read so the provider can drop it safely.

Try these changes yourself.

1. Change priceInr to a string in v2 and watch both pacts fail.
2. Remove stock from v1 and confirm it still passes.
3. Make v2 return 404 and read the status message.

---

## 6. When to Use It

Contract tests pay off when callers deploy separately.

![Contract tests fit many teams and separate deploys and old mobile versions while integration tests suffice for one team shipping together](../images/contract-testing/choose.png)

*Pick by who owns and deploys each side.*

---

## 7. Interview Questions

These come up in microservice rounds.

| Question | Short Answer |
|---|---|
| Why do contract tests exist if both sides have tests? | Each side tests against its own idea of the other. A pact makes them agree on one file. |
| Who writes the contract in consumer driven testing? | The consumer. The provider verifies every consumer's pact in CI. |
| Pact or OpenAPI schema checks? | Pact for many consumers that need named breaks. Schema checks for public APIs with unknown callers. |

---

## 8. Quick Revision

Here is the lesson in five lines.

- Separate suites can both pass while production breaks.
- Consumers test against a mock and record a pact of what they read.
- A broker stores pacts and provider CI verifies all of them.
- OpenAPI schema checks catch drift without consumer code.
- Use contracts for many teams and plain integration tests for one.

This completes Module 12. The next lesson **Response Caching** opens the API performance module by serving repeated reads faster.
