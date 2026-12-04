# Error Handling

*JavaScript › Asynchronous JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-error-handling

Module 11 covered try catch and throw in general but every example there ran synchronously without ever touching a callback promise or an awaited call.

Asynchronous code needs its own error handling approach for each style covered so far in this module since a plain synchronous try catch doesn't automatically catch every kind of asynchronous failure.

![Each asynchronous style needs its own error handling approach](../images/js-error-handling/1789450662270-994750800.png)

*Callbacks promises and async await all behave differently here*

---

## 1. Why A Plain Try Catch Isn't Enough

Wrapping an asynchronous call in a plain try catch without await does nothing useful since the function starting the async work has already returned long before the failure actually happens.

```javascript
process.on("uncaughtException", (err) => {
    console.log("escaped to the process level instead of being caught:", err.message);
});
function delayedFail() {
    setTimeout(() => { throw new Error("too late for this try catch"); }, 5);
}
try {
    delayedFail();
} catch (err) {
    console.log("this never runs since the throw happens after try already finished");
}
```

> 💡 **What Is Async Error Handling?**
> 
> Async error handling is the set of techniques for catching a failure that happens after the surrounding synchronous code has already finished running. Each asynchronous style callbacks promises and async await requires its own specific approach to catching that later failure.

---

## 2. Error Handling With Callbacks

The error first pattern from earlier in this module is the standard way callback based code reports a failure since there's no surrounding try catch that could ever intercept it automatically.

```javascript
function readValue(id, callback) {
    setTimeout(() => {
        if (id < 0) return callback(new Error("invalid id"));
        callback(null, id * 2);
    }, 5);
}
readValue(-1, (err, value) => {
    if (err) console.log("failed:", err.message);
    else console.log("value:", value);
});
```

---

## 3. Error Handling With Promises

A rejected promise is handled with catch attached directly to the chain and any error thrown inside a then callback is automatically converted into a rejection the next catch picks up.

```javascript
function riskyStep(shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error("step failed")) : resolve("ok"), 5);
    });
}
riskyStep(true)
    .then((result) => console.log(result))
    .catch((err) => console.log("caught:", err.message));
```

---

## 4. Unhandled Rejections

A rejected promise with no catch anywhere in its chain becomes an unhandled rejection which Node reports as a warning and in newer versions can even crash the process entirely.

![A rejection with no catch attached anywhere](../images/js-error-handling/1789450663045-986598498.png)

*Node reports this as an unhandled promise rejection*

> **Always Attach A Catch**
> 
> Every promise chain should end with a catch even if it just logs the failure since an unhandled rejection can silently hide a real bug or crash a newer Node process entirely.

---

## 5. Error Handling With Async Await

Wrapping await in a normal try catch works correctly since await converts a rejection into a real thrown error right at the exact line where the await happens.

![try catch works correctly around await](../images/js-error-handling/1789450663596-563249656.png)

*The rejection becomes a real thrown error at that exact line*

```javascript
function riskyStep(shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error("step failed")) : resolve("ok"), 5);
    });
}
async function run() {
    try {
        let result = await riskyStep(true);
        console.log(result);
    } catch (err) {
        console.log("caught:", err.message);
    }
}
run();
```

---

## 6. Mixing Callback Based Code With Async Await

A callback based API can still be used inside an async function by wrapping it in a promise first which lets that same code benefit from a normal try catch afterward.

![Wrapping a callback API in a promise first](../images/js-error-handling/1789450664146-52920744.png)

*This lets async await and try catch work normally afterward*

```javascript
function oldStyleRead(id, callback) {
    setTimeout(() => {
        if (id < 0) return callback(new Error("invalid id"));
        callback(null, id * 2);
    }, 5);
}
function readAsPromise(id) {
    return new Promise((resolve, reject) => {
        oldStyleRead(id, (err, value) => err ? reject(err) : resolve(value));
    });
}
async function run() {
    try {
        let value = await readAsPromise(-1);
        console.log(value);
    } catch (err) {
        console.log("caught:", err.message);
    }
}
run();
```

> 💡 **An Analogy For Async Error Handling**
> 
> Handling an asynchronous failure is like receiving bad news by mail instead of in person. The messenger who delivered the original request has already left so a completely separate system has to be in place to catch that news whenever it eventually arrives.

---

## 7. Catching Multiple Awaits In One Try Block

A single try block can wrap several sequential await calls and the very first one that rejects stops execution right there and jumps straight into the matching catch.

```javascript
function step(name, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(name + " failed")) : resolve(name + " ok"), 5);
    });
}
async function run() {
    try {
        let a = await step("first", false);
        console.log(a);
        let b = await step("second", true);
        console.log(b); // never reached
        let c = await step("third", false);
        console.log(c); // never reached either
    } catch (err) {
        console.log("stopped at:", err.message);
    }
}
run();
```

---

## 8. A Quick Reference Table

| Style | How Errors Are Caught |
|---|---|
| Callbacks | an error first argument checked inside the callback itself |
| Promises | a catch attached somewhere in the chain |
| async await | a normal try catch wrapped around the await |
| Callback API used inside async | wrap it in a promise first then await and catch it |

---

## 9. Common Mistakes

- Wrapping an asynchronous call in try catch without actually awaiting it
- Leaving a promise chain without a catch and risking an unhandled rejection
- Forgetting a callback based API needs its own error first check instead of try catch
- Assuming an error thrown inside a plain callback will somehow reach an outer try catch

---

## 10. Key Takeaways

- A plain try catch does nothing useful around code that isn't actually awaited
- Callback based code relies on the error first pattern instead of try catch
- A promise chain should always end with a catch to avoid an unhandled rejection
- await converts a rejection into a real thrown error a normal try catch can handle
- A callback API can be wrapped in a promise so async await and try catch still work

