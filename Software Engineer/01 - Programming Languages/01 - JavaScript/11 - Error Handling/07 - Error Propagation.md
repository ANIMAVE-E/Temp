# Error Propagation

*JavaScript › Error Handling*

Source: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-error-propagation

Earlier topics in this module showed a single try catch pair in isolation without ever explaining what happens once real programs call functions many layers deep.

Error propagation describes exactly that journey since a thrown error keeps traveling upward through every calling function until something finally catches it or the program crashes.

![An error travels upward through every calling function](../images/js-error-propagation/1789371848476-179170464.png)

*This continues until a catch block intercepts it or nothing does*

---

## 1. What Error Propagation Means

When a function throws and doesn't catch the error itself JavaScript looks at whoever called that function next and keeps moving upward one level at a time until a catch block is found.

> 💡 **What Is Error Propagation?**
> 
> Error propagation is the process of a thrown error moving upward through the chain of functions that called each other until it reaches a catch block able to handle it. If it never reaches one the error propagates all the way out and crashes the program.

---

## 2. Propagation Through Multiple Function Calls

A thrown error doesn't stop at the function that threw it since JavaScript keeps unwinding through every calling function in order until a catch block somewhere along that chain finally handles it.

```javascript
function innermost() {
    throw new Error("deep inside the call chain");
}
function middle() {
    innermost();
}
function outer() {
    middle();
}
try {
    outer();
} catch (err) {
    console.log("caught at the very top:", err.message);
}
```

---

## 3. Propagation Stops At The Nearest Catch

The very first catch block encountered while unwinding upward is the one that handles the error and propagation stops there completely regardless of how many more functions sit above it.

![Propagation ends at the first catch block found](../images/js-error-propagation/1789371849325-468524731.png)

*Functions above that point never even see the error*

```javascript
function innermost() {
    throw new Error("something broke");
}
function middle() {
    try {
        innermost();
    } catch (err) {
        console.log("middle caught it:", err.message);
    }
}
function outer() {
    middle();
    console.log("outer continues normally since middle already handled it");
}
outer();
```

---

## 4. An Uncaught Error Crashes The Program

If an error propagates all the way through every calling function without ever meeting a catch block Node prints the stack trace and terminates the process entirely.

```javascript
function willEscape() {
    throw new Error("nothing above this catches it");
}
try {
    willEscape();
} catch (err) {
    console.log("caught here so the process keeps running:", err.message);
}
```

---

## 5. Propagation In Asynchronous Code Behaves Differently

An error thrown inside an async function doesn't propagate synchronously since it instead rejects the promise that function returns and a normal try around the call won't catch it unless await is used.

![Async errors reject a promise instead of throwing directly](../images/js-error-propagation/1789371849894-470080749.png)

*await is what lets a synchronous looking try actually catch it*

```javascript
async function riskyAsync() {
    throw new Error("thrown inside an async function");
}
async function run() {
    try {
        await riskyAsync();
    } catch (err) {
        console.log("caught with await:", err.message);
    }
}
run();
```

---

## 6. Wrapping And Re Throwing Along The Chain

A middle layer often catches a low level error and re throws a more meaningful one instead so the failure reaching the top makes sense at that layer's own level of abstraction.

![Each layer wraps a lower level failure in its own terms](../images/js-error-propagation/1789371850458-67773476.png)

*The top layer receives an error it can actually act on*

```javascript
class DataAccessError extends Error {
    constructor(message) { super(message); this.name = "DataAccessError"; }
}
function readFromDatabase() {
    throw new Error("connection refused");
}
function getUser(id) {
    try {
        return readFromDatabase();
    } catch (err) {
        throw new DataAccessError("could not load user " + id);
    }
}
try {
    getUser(42);
} catch (err) {
    console.log(err.name, ":", err.message);
}
```

> 💡 **An Analogy For Error Propagation**
> 
> Error propagation is like a message passed up a chain of command when a worker on the ground can't resolve a problem alone. Each level either resolves it directly or passes it further up until someone with enough authority finally handles it.

---

## 7. Why Catching Too Early Can Hide Bugs

Catching an error at the very bottom of a call chain and silently swallowing it prevents higher level code from ever knowing something went wrong which often turns a small failure into a much harder one to trace later.

```javascript
function readSetting() {
    try {
        throw new Error("setting file missing");
    } catch (err) {
        // swallowed silently which hides the real problem from callers
    }
    return undefined;
}
let value = readSetting();
console.log("value is", value, "and nobody upstream knows why");
```

---

## 8. A Quick Reference Table

| Situation | What Happens |
|---|---|
| No catch anywhere in the chain | the error propagates all the way out and crashes the program |
| A catch exists partway up the chain | propagation stops there and functions above never see it |
| An async function throws | the returned promise rejects instead of throwing synchronously |
| A middle layer catches and re throws | callers receive a more meaningful error for their own context |

---

## 9. Common Mistakes

- Catching an error too early and silently discarding information callers actually need
- Forgetting await is required to catch an error thrown inside an async function
- Assuming a thrown error automatically stops at the function that threw it
- Re throwing without wrapping and losing the original error's context along the way

---

## 10. Key Takeaways

- An uncaught error keeps propagating upward through every calling function
- Propagation stops at the first catch block found along that chain
- An error with no catch anywhere in the chain crashes the entire program
- Async errors reject a promise rather than propagating synchronously
- Wrapping and re throwing lets each layer express a failure in its own terms

