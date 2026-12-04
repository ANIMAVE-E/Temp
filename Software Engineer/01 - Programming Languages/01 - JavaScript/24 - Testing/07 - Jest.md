# Jest

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-jest

Earlier topics in this module hand rolled small assertion and mocking helpers to demonstrate the underlying ideas from first principles.

Jest bundles all of those same ideas together into one complete testing framework with a test runner built in assertions and mocking support all ready to use immediately after installation.

![Jest bundles a test runner assertions and mocking into one complete framework](../images/js-jest/1789585199388-531458100.png)

*This is exactly what earlier topics in this module built by hand piece by piece*

---

## 1. describe And test Blocks

describe groups several related tests together under one readable label while test or its shorter alias it defines a single individual test case inside that group.

![describe groups related tests while test defines one individual case](../images/js-jest/1789585200872-661021513.png)

*Both functions together shape how a real Jest test file gets organized*

```javascript
// describe("calculator", () => {
//     test("adds two numbers", () => {
//         expect(1 + 1).toBe(2);
//     });
// });
function add(a, b) {
    return a + b;
}
console.log(add(1, 1) === 2);
```

---

## 2. The expect Matcher Syntax

expect wraps a value and returns a chainable object offering matcher methods like toBe which throws whenever the actual value doesn't equal what was expected.

![expect wraps a value and offers a chainable matcher like toBe](../images/js-jest/1789585201771-933663703.png)

*This same chainable style appears throughout nearly every Jest test file*

```javascript
function expect(actual) {
    return {
        toBe(expected) {
            if (actual !== expected) {
                throw new Error("expected " + expected + " but got " + actual);
            }
        }
    };
}
expect(2 + 2).toBe(4);
console.log("matcher passed");
```

---

## 3. Common Built In Matchers

Real Jest ships far more matchers beyond toBe covering deep object equality truthiness array membership and thrown errors among several others.

```javascript
let matchers = ["toBe", "toEqual", "toBeTruthy", "toContain", "toThrow"];
console.log(matchers.length === 5);
console.log(matchers.includes("toEqual"));
```

> 💡 **What Is Jest?**
> 
> Jest is a complete testing framework bundling a test runner assertions and mocking support together. Tests are grouped with describe defined with test or it and checked with a chainable expect matcher syntax like toBe.

---

## 4. Setup And Teardown With beforeEach And afterEach

beforeEach runs right before every single test in a describe block while afterEach runs right after which together avoid repeating the exact same setup and cleanup code in every test.

![beforeEach runs before every test while afterEach runs right after](../images/js-jest/1789585203027-759781542.png)

*This avoids repeating the exact same setup and cleanup in every single test*

```javascript
// beforeEach(() => { cart = createCart(); });
function createCart() {
    return { items: [] };
}
let cart = createCart();
cart.items.push("book");
console.log(cart.items.length === 1);
```

---

## 5. Mocking With jest.fn

jest.fn creates a mock function automatically tracking every call it receives which is exactly the same call tracking idea the mocking and spying topics built by hand earlier.

```javascript
// let mockFn = jest.fn();
function createMockFn() {
    let calls = [];
    function mock(...args) {
        calls.push(args);
    }
    mock.mock = { calls };
    return mock;
}
let mockFn = createMockFn();
mockFn("hello");
console.log(mockFn.mock.calls.length === 1);
console.log(mockFn.mock.calls[0][0] === "hello");
```

---

## 6. Running Jest From The Command Line

Jest discovers every file matching a test naming pattern across a project and runs them all together reporting a single combined pass or fail summary.

```javascript
// npx jest
let discoveredFiles = ["calculator.test.js", "cart.test.js"];
console.log(discoveredFiles.every(name => name.includes(".test.")));
```

> **Jest Runs Test Files Matching A Pattern**
> 
> By default Jest automatically discovers any file ending in .test.js or living inside a __tests__ folder without needing that file listed anywhere manually.

---

## 7. An Analogy For Jest

Jest behaves like a fully equipped workshop handing a developer every tool needed for testing already assembled rather than requiring each tool to be built by hand first.

> 💡 **An Analogy For Jest**
> 
> Jest is like a fully equipped workshop handing a developer every testing tool already assembled. A test runner assertions and mocking support all arrive ready to use instead of needing to be built by hand first.

---

## 8. Testing Asynchronous Code In Jest

A test function can itself be declared async letting it await a real promise before its matcher assertions actually run against the resolved value.

```javascript
// test("resolves with a user", async () => {
//     let user = await fetchUser(1);
//     expect(user.name).toBe("Maya");
// });
function fetchUser(id) {
    return Promise.resolve({ id, name: "Maya" });
}
async function run() {
    let user = await fetchUser(1);
    console.log(user.name === "Maya");
}
run();
```

---

## 9. Common Mistakes

- Forgetting describe alone doesn't run anything without an actual test inside it
- Confusing toBe's strict comparison with toEqual's deep object comparison
- Sharing mutable state between tests instead of resetting it in beforeEach
- Writing a test so broad it never actually calls a chainable matcher at all

---

## 10. Key Takeaways

- Jest bundles a test runner assertions and mocking into one complete framework
- describe groups related tests while test or it defines one individual case
- expect returns a chainable object offering matchers like toBe and toEqual
- beforeEach and afterEach avoid repeating the same setup and cleanup code
- jest.fn creates a mock function automatically tracking every call it receives

