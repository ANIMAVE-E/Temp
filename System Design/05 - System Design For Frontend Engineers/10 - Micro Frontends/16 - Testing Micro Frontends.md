# Testing Micro Frontends

*System Design For Frontend Engineers › Micro Frontends*

Source: https://algorithmxlr8.io/frontend-system-design/testing-micro-frontends

Testing five apps that meet only in the browser is harder than testing one. Each team ships alone and nobody runs the whole page before a release. The tests must catch breaks at the seams without making teams wait on each other.

![Apps are tested alone and then at their contracts and together in staging with synthetic checks in production](../images/testing-micro-frontends/overview.png)

*Test each app alone and then test the seams.*

This lesson covers the adapted pyramid and isolated tests with a mock shell. Then contracts and shell integration and a few journeys and failure modes and production checks.

---

## 1. Understanding the Terms

These words come up in every micro frontend test plan.

- **Mock shell:** A fake host that gives an app fake auth and a fake bus and a fake router.
- **Dev sandbox:** A small local page that mounts one app inside the mock shell.
- **Consumer driven contract:** The consumer writes its expectations and they run in the provider's CI.
- **Staging manifest:** The list of remote versions that the staging shell loads.
- **Synthetic check:** A scripted journey that runs against production on a schedule.

> 💡 **Think of It Like This**
> 
> Think of the annual day function at a school in Nagpur.
> 
> Each class practises its dance alone many times. The stage teacher checks that every class gave the sound person the right song list. Then the school runs one dress rehearsal on the real stage.
> 
> **Class practice is the unit test and the song list check is the contract. The dress rehearsal is the end to end journey.**

---

## 2. The Pyramid for Micro Frontends

The shape stays the same but the middle layer changes meaning.

![Unit tests at the base and contract tests in the middle and a few journeys on top](../images/testing-micro-frontends/pyramid.png)

*Most tests live inside one app and very few cross apps.*

Each team owns a wide base of fast tests in its own repo. The middle guards the boundaries. The top holds only journeys that make money or keep users signed in.

---

## 3. Testing an App in Isolation

An app that needs the full store to run cannot be tested quickly.

![The mock shell swaps auth and bus and router and other remotes for fakes](../images/testing-micro-frontends/harness.png)

*Every real service gets a simple fake.*

Each app receives its host through one `mount(el, shell)` call. Tests pass a mock shell and assert on what rendered and which events went out. The same mock powers a local dev sandbox where the cart runs alone with a test user.

---

## 4. Contracts at the Boundaries

The **Communication Between Micro Frontends** lesson defined event schemas. Here those schemas become tests.

A shared schema checks the shape of `cart:updated` and the props each app accepts. It does not say who reads which field. So the header writes a consumer contract listing the fields it uses.

![Header expectations run in cart CI and decide whether the cart build ships](../images/testing-micro-frontends/cdc.png)

*The consumer's expectations block the provider's build.*

Cart now learns about a break before merging. It is the gate that **Independent Deployments and Versioning** ran before a canary.

---

## 5. Shell Integration and End to End Journeys

Contracts prove the shapes match. Integration tests prove the apps actually load together.

- **Shell integration:** The shell loads real remotes from the staging manifest and checks each slot mounts.
- **Critical journeys:** Sign in and add to cart and checkout run in Playwright.
- **Where they run:** On the preview deployments from Module 9 and then staging.
- **Who owns them:** A small shared group with one person from each team on rotation.

Keep journeys to a handful because each one is slow and breaks for many reasons.

> **Golden Rule**
> 
> Golden Rule: Push each check to the lowest layer that can catch the bug. Only real cross app flows earn an end to end test.

---

## 6. Flaky Tests and Test Data

A flaky journey teaches teams to ignore red builds.

- **Seeded data:** Each run creates its own user and cart through an API and never shares them.
- **Wait on signals:** Wait for an element or event and never a fixed delay.
- **Quarantine fast:** A test that flakes twice moves to a non blocking lane with an owner.

---

## 7. Failure Modes and Quality Checks

A remote can fail in ways a monolith never does. Test each case on purpose.

| Case | What the test expects |
|---|---|
| Remote offline | The shell shows a fallback in that slot and the rest of the page works |
| Slow remote | A skeleton appears and a timeout swaps in the fallback |
| Version mismatch | An old payload is still read or the app logs a clear contract error |
| Visual change | Each app compares its own screens as in the **Shared Design System Across Teams** lesson |
| Accessibility | Each app runs axe on its screens and the shell checks focus moves between apps |

In production synthetic checks run checkout every few minutes and page the owner on failure.

---

## 8. A Real Story: The Mask Shop That Trusted Nothing

Majuli in Assam is a river island known for hand made masks. A small shop there sells them online.

Founder Rituparna Barooah split the store into header and catalog and cart apps. Developer Dhrubajyoti Rajkhowa found that a cart test needed all three apps running on his laptop.

> 💡 **Step by Step**
> 
> - Dhrubajyoti built a mock shell and a sandbox page so the cart ran alone.
> - A cart release renamed `count` and the header badge showed nothing.
> - Lead Bornali Borkakoti asked the header team to write a consumer contract.
> - That contract ran in cart CI and blocked the next rename before merge.
> - The team still had forty Playwright journeys and half flaked.
> - Bornali cut them to three journeys with seeded users and added a synthetic checkout check.

![The Majuli shop moved to a mock shell and a consumer contract and three stable journeys](../images/testing-micro-frontends/story.png)

*Isolation and contracts and fewer journeys made the suite trusted.*

Builds dropped from forty minutes to nine and red builds meant something again.

---

## 9. A Tiny Test Runner in Node

This script has its own `test` and `expectEqual` helpers. It runs a cart unit test and a header contract on two payloads and a shell test with the cart offline.

```js
const results = [];

function test(name, fn) {
  try {
    fn();
    results.push({ name, ok: true });
    console.log(`PASS  ${name}`);
  } catch (err) {
    results.push({ name, ok: false });
    console.log(`FAIL  ${name}`);
    console.log(`      ${err.message}`);
  }
}

function expectEqual(actual, expected, label) {
  const a = JSON.stringify(actual);
  const e = JSON.stringify(expected);
  if (a !== e) throw new Error(`${label}: expected ${e} but got ${a}`);
}

function createMockShell() {
  const published = [];
  return {
    auth: { getUser: () => ({ id: "u1", name: "Test User" }) },
    bus: { publish: (type, payload) => published.push({ type, payload }) },
    router: { path: "/cart" },
    published,
  };
}

function createCartApp(shell) {
  const items = [];
  return {
    add(sku, price) {
      items.push({ sku, price });
      const total = items.reduce((s, i) => s + i.price, 0);
      shell.bus.publish("cart:updated", { version: 1, count: items.length, total });
    },
  };
}

const headerContract = {
  event: "cart:updated",
  version: 1,
  fields: { count: "number", total: "number" },
};

function checkContract(contract, payload) {
  const problems = [];
  if (payload.version !== contract.version) problems.push(`version ${payload.version}`);
  for (const [field, type] of Object.entries(contract.fields)) {
    if (typeof payload[field] !== type) problems.push(`${field} is ${typeof payload[field]}`);
  }
  return problems;
}

function loadShell(manifest, network) {
  return manifest.map((remote) => {
    const res = network[remote.name];
    if (!res || res.status !== 200) return { slot: remote.name, view: "fallback" };
    return { slot: remote.name, view: `${remote.name}@${remote.version}` };
  });
}

console.log("Unit tests with a mock shell");
test("cart publishes cart:updated after add", () => {
  const shell = createMockShell();
  const cart = createCartApp(shell);
  cart.add("mask-01", 450);
  cart.add("mask-02", 300);
  expectEqual(shell.published.length, 2, "events");
  expectEqual(shell.published[1].payload, { version: 1, count: 2, total: 750 }, "payload");
});

console.log("");
console.log("Consumer contract from header run in cart CI");
test("cart v1 payload meets header contract", () => {
  const shell = createMockShell();
  createCartApp(shell).add("mask-01", 450);
  expectEqual(checkContract(headerContract, shell.published[0].payload), [], "problems");
});
test("cart v2 payload with renamed field meets header contract", () => {
  const v2Payload = { version: 1, itemCount: 1, total: 450 };
  expectEqual(checkContract(headerContract, v2Payload), [], "problems");
});

console.log("");
console.log("Shell integration with staging manifest");
test("offline remote shows fallback and others render", () => {
  const manifest = [
    { name: "header", version: "2.4.0" },
    { name: "catalog", version: "5.1.2" },
    { name: "cart", version: "3.0.1" },
  ];
  const network = { header: { status: 200 }, catalog: { status: 200 }, cart: { status: 503 } };
  expectEqual(loadShell(manifest, network), [
    { slot: "header", view: "header@2.4.0" },
    { slot: "catalog", view: "catalog@5.1.2" },
    { slot: "cart", view: "fallback" },
  ], "slots");
});

const passed = results.filter((r) => r.ok).length;
console.log("");
console.log(`Summary: ${passed} passed, ${results.length - passed} failed, ${results.length} total`);
```

Save it as mfe-tests.mjs and run `node mfe-tests.mjs` to see this output.

```plaintext
Unit tests with a mock shell
PASS  cart publishes cart:updated after add

Consumer contract from header run in cart CI
PASS  cart v1 payload meets header contract
FAIL  cart v2 payload with renamed field meets header contract
      problems: expected [] but got ["count is undefined"]

Shell integration with staging manifest
PASS  offline remote shows fallback and others render

Summary: 3 passed, 1 failed, 4 total
```

The renamed field fails in cart CI before any user sees it. The offline cart becomes a fallback while the other apps render.

---

## 10. Common Mistakes

These show up in most first attempts.

- **Testing only through the full page.** Tests are slow and fail for reasons the team does not own.
- **Schemas with no consumer contracts.** A valid payload still drops a field the header reads.
- **Dozens of browser journeys.** Flakes grow until nobody trusts the suite.
- **Never testing an offline remote.** One failed app blanks the whole page in production.

---

## 11. Interview Questions

These come up when interviewers ask how apps avoid breaking each other.

| Question | Short Answer |
|---|---|
| How does the pyramid change? | Many tests per app and contracts at seams and a few journeys. |
| How do you test one app alone? | Mount it in a mock shell with fake auth and a fake bus and a fake router. |
| What is a consumer driven contract? | Consumer expectations that run in the provider's CI. |
| Who owns the cross app journeys? | A shared group with one person per team on rotation. |
| Which failure modes do you test? | An offline remote and a slow remote and a version mismatch. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Keep most tests inside each app.
- Test each app alone with a mock shell and a local sandbox.
- Turn event and prop schemas into consumer driven contracts.
- Run a few shared Playwright journeys on preview and staging.
- Seed data per run and quarantine flaky tests.
- Test offline and slow remotes and version mismatch on purpose.
- Watch production with synthetic checks.

The next lesson **Migrating a Monolith to Micro Frontends** shows how to move an existing app over one piece at a time.
