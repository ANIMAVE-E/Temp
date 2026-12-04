# Promise States

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-promise-states

Module 12 introduced promises broadly including a brief mention of their three possible states.

This topic focuses specifically on those states in depth since understanding exactly when and how a promise moves between them explains a huge amount of promise behavior seen throughout this module.

![A promise moves from pending to one final state](../images/js-promise-states/1789451444818-759940415.png)

*It settles as either fulfilled or rejected*

---

## 1. The Three States In Detail

Every promise starts in the pending state and eventually transitions into exactly one of two final states which together represent every possible outcome a promise can ever reach.

> 💡 **What Are Promise States?**
> 
> Promise states describe where a promise currently stands in its lifecycle. A promise starts pending meaning no result yet exists and eventually becomes either fulfilled with a successful value or rejected with a reason describing what went wrong.

---

## 2. Pending Is Always The Starting Point

Every promise begins pending the instant it's created regardless of what its executor eventually does and it remains pending for as long as neither resolve nor reject has been called yet.

![Every promise starts out pending by default](../images/js-promise-states/1789451445564-538704443.png)

*It stays there until the executor settles it one way or another*

```javascript
let promise = new Promise((resolve) => {
    setTimeout(() => resolve("done"), 10);
});
console.log(promise); // Promise { <pending> } at this exact moment
```

---

## 3. Fulfilled Means Success

A promise becomes fulfilled the moment resolve is called inside its executor and from that point forward it carries the value passed into resolve for any then callback to receive.

```javascript
let promise = Promise.resolve("success value");
promise.then((value) => console.log("fulfilled with:", value));
```

---

## 4. Rejected Means Failure

A promise becomes rejected the moment reject is called or an error is thrown inside its executor and from that point forward it carries the reason passed into reject for any catch callback to receive.

```javascript
let promise = Promise.reject(new Error("failure reason"));
promise.catch((err) => console.log("rejected with:", err.message));
```

---

## 5. Settled Describes Either Final State

Settled is a general term covering both fulfilled and rejected together since both represent a promise that has reached its final outcome and can never move to a different state again.

![Fulfilled and rejected are both considered settled](../images/js-promise-states/1789451446143-30244982.png)

*Neither one can ever transition to the other afterward*

```javascript
let promise = new Promise((resolve, reject) => {
    resolve("first call wins");
    reject(new Error("this is silently ignored"));
});
promise.then((value) => console.log(value)); // first call wins
```

---

## 6. There's No Direct Way To Read A Promise's State

JavaScript deliberately doesn't expose a property or method for reading a promise's current state synchronously since then and catch are the only sanctioned way to react to whatever state it eventually reaches.

![A promise's state can't be read synchronously](../images/js-promise-states/1789451446695-334782464.png)

*then and catch remain the only way to actually observe it*

> **Console Logging Shows State As A Convenience**
> 
> The pending or fulfilled label shown when logging a promise directly in a console is purely a debugging convenience and not something real code can rely on reading programmatically.

> 💡 **An Analogy For Promise States**
> 
> A promise's state is like a sealed envelope containing either good news or bad news. It starts unopened representing pending and once opened it becomes permanently either good news or bad news with no way to reseal or change what's inside.

---

## 7. Once Settled A Promise Never Changes

Calling resolve or reject again after a promise has already settled has absolutely no effect at all since the very first call to either one is the only one that actually matters.

```javascript
let promise = new Promise((resolve) => {
    resolve("original value");
    resolve("this second call does nothing");
});
promise.then((value) => console.log(value)); // original value
```

---

## 8. A Quick Reference Table

| State | Meaning | How To Observe It |
|---|---|---|
| pending | no outcome yet | no direct way since then hasn't fired yet |
| fulfilled | succeeded with a value | the then callback receives the value |
| rejected | failed with a reason | the catch callback receives the reason |

---

## 9. Common Mistakes

- Assuming a promise's state can be read synchronously like a normal property
- Expecting calling resolve twice to somehow overwrite an already settled value
- Confusing settled with fulfilled when settled actually covers both final states
- Forgetting a rejected promise stays rejected forever once it has actually settled

---

## 10. Key Takeaways

- Every promise starts pending and settles into exactly one final state
- Fulfilled means resolve was called and carries a success value
- Rejected means reject was called or an error was thrown and carries a reason
- Settled is the umbrella term covering both fulfilled and rejected
- A settled promise can never change to a different state afterward

