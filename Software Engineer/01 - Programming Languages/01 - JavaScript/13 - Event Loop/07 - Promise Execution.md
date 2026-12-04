# Promise Execution

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-promise-execution

Earlier topics in this module built up the call stack the event loop and both the microtask and macrotask queues piece by piece.

This topic ties all of that together by looking specifically at how a promise's own code actually runs against those exact mechanics from the moment it's created to the moment its callbacks finally execute.

![A promise's executor runs synchronously while then runs later](../images/js-promise-execution/1789451236847-753687132.png)

*These two halves of a promise behave very differently in timing*

> 💡 **What Is Promise Execution Timing?**
> 
> Promise execution timing describes exactly when each part of a promise actually runs relative to the call stack and the microtask queue. The executor function runs synchronously while every then catch or finally callback always defers to the microtask queue.

---

## 1. The Executor Runs Synchronously

The function passed into new Promise called the executor runs immediately and synchronously the instant the Promise constructor is called rather than being deferred or scheduled anywhere.

![The executor runs immediately on the call stack](../images/js-promise-execution/1789451241163-331828700.png)

*It isn't scheduled as a microtask or macrotask at all*

```javascript
console.log("before");
new Promise((resolve) => {
    console.log("executor runs immediately");
    resolve("value");
});
console.log("after");
// logs before then executor runs immediately then after
```

---

## 2. Then Always Defers Even On An Already Resolved Promise

Calling then on a promise that has already resolved still schedules its callback as a microtask rather than running it immediately which keeps promise behavior consistent regardless of timing.

![then always defers to a microtask no matter the promise's state](../images/js-promise-execution/1789451241712-612047557.png)

*This consistency is a deliberate guarantee of how promises work*

```javascript
let resolved = Promise.resolve("already done");
console.log("before then");
resolved.then((value) => console.log("callback runs later:", value));
console.log("after then");
// logs before then, after then, then the callback runs later
```

---

## 3. Walking Through A Full Example

Combining an executor a synchronous log statement and a chained then call shows exactly how these pieces interleave once the full picture from this module is put together.

```javascript
console.log("script start");
new Promise((resolve) => {
    console.log("executor runs synchronously");
    resolve("resolved value");
}).then((value) => {
    console.log("then callback:", value);
});
setTimeout(() => console.log("timer callback"), 0);
console.log("script end");
// logs script start, executor runs synchronously, script end, then callback, timer callback
```

---

## 4. Why The Order Comes Out This Way

Every synchronous statement including the executor itself runs first since none of it is scheduled at all and only once the stack is empty does the microtask queue drain before the timer's macrotask finally gets a turn.

![Synchronous code runs first then microtasks then one macrotask](../images/js-promise-execution/1789451242280-466004341.png)

*This exact cycle is the full picture built up across this module*

> **The Executor Isn't Special In Timing**
> 
> The executor behaves like any other synchronous code since the only part of a promise that actually gets scheduled is a callback attached through then catch or finally.

---

## 5. Chained Then Calls Each Add Their Own Microtask

Each additional then in a chain schedules its own separate microtask once the promise before it settles which means a long chain can take several full microtask cycles to fully resolve rather than running all at once.

```javascript
Promise.resolve("start")
    .then((v) => { console.log("first then:", v); return "next"; })
    .then((v) => { console.log("second then:", v); return "last"; })
    .then((v) => console.log("third then:", v));
console.log("synchronous code runs before any of the then callbacks");
```

> 💡 **An Analogy For Promise Execution**
> 
> A promise executor is like signing a contract in person right at that exact moment while then is like leaving instructions to be carried out later whenever the right conditions are finally met. One happens immediately and the other always waits its turn.

---

## 6. Rejections Follow The Same Timing Rules

A rejected promise's catch callback defers to the microtask queue in exactly the same way a fulfilled promise's then callback does since both settle through the identical underlying scheduling mechanism.

```javascript
console.log("before");
Promise.reject(new Error("failed"))
    .catch((err) => console.log("catch runs as a microtask:", err.message));
console.log("after");
// logs before then after then the catch callback
```

---

## 7. An Error Thrown Inside An Executor Becomes A Rejection

Throwing synchronously inside an executor doesn't crash the surrounding code since JavaScript automatically converts that thrown error into a rejection of the promise being created.

```javascript
let promise = new Promise(() => {
    throw new Error("thrown inside the executor");
});
promise.catch((err) => console.log("automatically became a rejection:", err.message));
```

---

## 8. A Quick Reference Table

| Part Of A Promise | When It Runs |
|---|---|
| The executor function | immediately and synchronously when the promise is created |
| resolve or reject being called | immediately inside the executor wherever it's called |
| A then catch or finally callback | always deferred as a microtask regardless of promise state |
| A chained then further down the chain | its own separate microtask once the previous one settles |

---

## 9. Common Mistakes

- Assuming the executor itself runs asynchronously like a then callback does
- Expecting then to run immediately when called on an already resolved promise
- Forgetting each link in a then chain adds its own separate microtask
- Confusing resolve being called with the moment a then callback actually runs

---

## 10. Key Takeaways

- A promise's executor function runs synchronously the moment it's created
- then catch and finally callbacks always defer to the microtask queue
- This holds true even when then is called on an already settled promise
- A chain of then calls resolves across multiple microtask cycles rather than all at once
- Understanding this ties together the call stack event loop and both queues from this module

