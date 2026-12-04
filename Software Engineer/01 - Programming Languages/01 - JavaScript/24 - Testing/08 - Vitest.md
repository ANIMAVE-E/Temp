# Vitest

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-vitest

Jest showed a complete testing framework built around describe test and a chainable expect matcher syntax.

Vitest offers nearly that exact same vocabulary while being built specifically around Vite's tooling which gives it a noticeably different setup style and faster everyday performance.

![Vitest is a modern testing framework built around Vite's own tooling](../images/js-vitest/1789585293534-612212524.png)

*It shares nearly the same API Jest already made familiar*

---

## 1. Explicit Imports Instead Of Globals

Jest relies on describe test and expect existing as global functions while Vitest instead expects those exact same functions to be imported explicitly from the vitest package itself.

![Jest relies on global functions while Vitest imports them explicitly](../images/js-vitest/1789585294837-704405787.png)

*This explicit import style fits naturally with a modern ESM based project*

```javascript
// import { describe, test, expect } from "vitest";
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
console.log("vitest style assertion passed");
```

---

## 2. Vitest Reuses Vite's Own Tooling

Vitest runs directly on top of Vite's existing build pipeline which lets it start up and rerun tests noticeably faster than a framework configuring its own separate transform step from scratch.

![Vitest reuses Vite's native ESM tooling directly](../images/js-vitest/1789585295741-610282505.png)

*This is exactly why it starts up and reruns tests noticeably faster*

```javascript
function startupTime(reusesViteTooling) {
    return reusesViteTooling ? "fast" : "slower";
}
console.log(startupTime(true) === "fast");
```

---

## 3. Native ESM And TypeScript Support

A Vitest project written in TypeScript or using ES modules directly needs essentially no extra configuration since Vitest already understands both through the exact same tooling Vite itself relies on.

```javascript
// export function add(a, b) { return a + b; }
function add(a, b) {
    return a + b;
}
console.log(add(2, 3) === 5);
```

> 💡 **What Is Vitest?**
> 
> Vitest is a modern testing framework built around Vite's own tooling sharing nearly the same describe test and expect vocabulary Jest already made familiar. It imports its functions explicitly and supports ESM and TypeScript natively.

---

## 4. API Compatibility With Jest

Vitest deliberately mirrors Jest's assertion and lifecycle vocabulary closely enough that a project migrating between the two frameworks often needs only minor adjustments.

![Vitest shares much of the same vocabulary Jest already established](../images/js-vitest/1789585296540-884875034.png)

*This shared vocabulary makes migrating between the two frameworks fairly painless*

```javascript
let sharedApi = ["describe", "test", "expect", "beforeEach", "afterEach"];
console.log(sharedApi.length === 5);
```

---

## 5. Mocking With vi.fn

Vitest's mocking utilities live under a vi namespace rather than Jest's jest namespace but vi.fn behaves the exact same way creating a mock function that tracks every call it receives.

```javascript
// let mockFn = vi.fn();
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
```

---

## 6. Watch Mode

Vitest's watch mode reruns only the tests actually affected by a recent file change rather than rerunning an entire suite from scratch every single time a file gets saved.

```javascript
// vitest --watch
function affectedTests(changedFile, allTests) {
    return allTests.filter(t => t.dependsOn.includes(changedFile));
}
let tests = [{ name: "a", dependsOn: ["math.js"] }, { name: "b", dependsOn: ["string.js"] }];
console.log(affectedTests("math.js", tests).length === 1);
```

> **Vitest Fits Naturally Into A Vite Project**
> 
> A project already using Vite for its build tooling gains Vitest with very little extra setup since both tools already share the exact same underlying configuration.

---

## 7. An Analogy For Vitest

Vitest behaves like a close cousin of Jest raised inside a different household still speaking a very familiar shared language while carrying its own distinct habits.

> 💡 **An Analogy For Vitest**
> 
> Vitest is like a close cousin of Jest raised inside a different household. It still speaks a very familiar shared language of describe test and expect while carrying its own distinct habits shaped by Vite's tooling.

---

## 8. Running Vitest From The Command Line

Vitest ships its own command line entry point discovering test files across a project the exact same way Jest does before reporting a combined pass or fail summary.

```javascript
// npx vitest run
let discoveredFiles = ["calculator.test.js", "cart.test.js"];
console.log(discoveredFiles.every(name => name.includes(".test.")));
```

---

## 9. Common Mistakes

- Assuming Vitest's functions are globally available the exact same way Jest's are
- Forgetting vi replaces jest as the namespace for mocking utilities
- Configuring Vitest separately when it could simply reuse an existing Vite config
- Expecting perfect one to one compatibility instead of nearly complete compatibility

---

## 10. Key Takeaways

- Vitest is a modern testing framework built directly around Vite's own tooling
- It imports describe test and expect explicitly rather than relying on globals
- Reusing Vite's tooling gives Vitest noticeably faster startup and reruns
- Vitest mirrors much of Jest's vocabulary easing migration between the two
- Mocking utilities live under a vi namespace instead of Jest's jest namespace

