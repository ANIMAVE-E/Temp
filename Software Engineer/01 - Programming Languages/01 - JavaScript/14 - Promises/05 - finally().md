# finally

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-finally-m14

Module 11's finally covered the block attached to a synchronous try catch structure which runs regardless of whether an error was thrown.

Promise.prototype.finally brings that exact same guarantee to a promise chain running its callback no matter whether the chain ultimately fulfills or rejects.

![promise.finally always runs regardless of the outcome](../images/js-finally-m14/1789451703549-951489326.png)

*This mirrors the synchronous finally block from Module 11*

---

## 1. What Promise Finally Guarantees

finally's callback runs once a promise settles whether that settlement was a fulfillment or a rejection which makes it ideal for cleanup work that needs to happen no matter what.

> 💡 **What Is Promise Finally?**
> 
> Promise finally is a method that runs a callback once a promise settles regardless of whether it fulfilled or rejected. It mirrors the synchronous finally block but for a promise chain and is commonly used for cleanup work like closing a loading indicator.

```javascript
Promise.resolve("success")
    .finally(() => console.log("finally runs on success too"))
    .then((value) => console.log("value still passes through:", value));
```

---

## 2. Finally's Callback Receives No Arguments

Unlike then or catch finally's callback receives neither a fulfilled value nor a rejection reason since its entire purpose is running the same cleanup regardless of which outcome actually happened.

![finally's callback has no way to see the actual outcome](../images/js-finally-m14/1789451704326-625832887.png)

*This is intentional since the same cleanup applies either way*

```javascript
Promise.reject(new Error("failed"))
    .finally((...args) => console.log("arguments received:", args.length)) // 0
    .catch((err) => console.log("the rejection is still handled separately:", err.message));
```

---

## 3. The Original Outcome Passes Through Finally Unchanged

Whatever finally's own callback returns is normally ignored entirely since the original fulfilled value or rejection reason continues on to whatever comes next in the chain unchanged.

![The original value or rejection passes straight through](../images/js-finally-m14/1789451704960-373304254.png)

*A normal return from finally doesn't affect it at all*

```javascript
Promise.resolve("original value")
    .finally(() => "this return value is ignored")
    .then((value) => console.log("still the original:", value));
```

---

## 4. Throwing Inside Finally Does Override The Outcome

The one exception is finally's callback itself throwing or returning a rejected promise since that genuinely does override whatever the original outcome was going to be.

![A thrown error inside finally does override the outcome](../images/js-finally-m14/1789451705558-582455685.png)

*This is the one case where finally's own result actually matters*

```javascript
Promise.resolve("original value")
    .finally(() => { throw new Error("finally itself failed"); })
    .then((value) => console.log("never reached"))
    .catch((err) => console.log("finally's own error took over:", err.message));
```

---

## 5. A Practical Cleanup Example

A common real world use is toggling a loading state on before a request starts and turning it back off inside finally regardless of whether that request eventually succeeds or fails.

```javascript
function simulateRequest(shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error("request failed")) : resolve("data"), 5);
    });
}
let loading = true;
simulateRequest(true)
    .then((data) => console.log("got:", data))
    .catch((err) => console.log("failed:", err.message))
    .finally(() => {
        loading = false;
        console.log("loading is now:", loading);
    });
```

> 💡 **An Analogy For Promise Finally**
> 
> Promise finally is like a cleaning crew that shows up after an event ends regardless of whether the event went well or poorly. Their job stays exactly the same either way since cleanup doesn't depend on how things actually turned out.

---

## 6. Finally Combined With Catch Placement

Where finally sits in a chain relative to catch matters since finally placed before catch still runs on the original rejection while one placed after catch runs after that rejection has already been handled.

```javascript
Promise.reject(new Error("failure"))
    .finally(() => console.log("runs before catch handles it"))
    .catch((err) => console.log("catch handles it afterward:", err.message))
    .finally(() => console.log("runs again after catch recovers"));
```

---

## 7. Finally Also Defers As A Microtask

Just like then and catch a finally callback always runs as a microtask even when attached to an already settled promise rather than running synchronously the moment it's called.

```javascript
console.log("before");
Promise.resolve("value").finally(() => console.log("finally runs as a microtask"));
console.log("after");
// logs before then after then the finally callback
```

---

## 8. A Quick Reference Table

| Behavior | Detail |
|---|---|
| Runs on fulfillment | yes |
| Runs on rejection | yes |
| Receives the value or reason | no arguments are passed at all |
| A normal return value | ignored and the original outcome passes through |
| Throwing inside finally | overrides the original outcome with the new error |

---

## 9. Common Mistakes

- Expecting finally's callback to receive the fulfilled value or rejection reason
- Assuming a normal return from finally changes what the next then receives
- Forgetting an error thrown inside finally itself does override the original outcome
- Placing finally in the wrong spot relative to catch and getting confused by the resulting order

---

## 10. Key Takeaways

- Promise finally runs regardless of whether the chain fulfills or rejects
- Its callback receives no arguments since it can't see the actual outcome
- A normal return from finally is ignored and the original outcome passes through
- Throwing inside finally itself does override the original outcome
- finally is commonly used for cleanup work like clearing a loading state

