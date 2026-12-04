# Promise.race

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-promiserace

Promise.all waits for everything and Promise.allSettled waits for everything too regardless of failures but neither one is built for reacting to just the very first result.

Promise.race settles the instant any single one of its input promises settles first whether that first one happens to fulfill or reject.

![Promise.race settles with whichever promise finishes first](../images/js-promiserace/1789451895174-173076044.png)

*It doesn't wait for the rest once the first one is decided*

---

## 1. What Promise.race Actually Does

Promise.race takes an iterable of promises and returns a new promise that settles the exact same way as whichever input promise happens to settle first.

> 💡 **What Is Promise.race?**
> 
> Promise.race is a static method that takes an iterable of promises and settles as soon as any one of them settles. Its own outcome exactly mirrors that first settled promise whether the winner fulfilled or rejected.

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
Promise.race([delay(30, "slow"), delay(5, "fast")])
    .then((result) => console.log("winner:", result)); // fast
```

---

## 2. The First To Settle Determines The Outcome

Whichever promise finishes first whether it fulfills or rejects becomes the only thing that matters for Promise.race's own result since every other input is effectively ignored afterward.

![The first promise to settle decides everything](../images/js-promiserace/1789451895923-618130698.png)

*Its own outcome becomes Promise.race's outcome directly*

---

## 3. A Rejection Can Win The Race Too

If the fastest promise happens to reject Promise.race itself rejects with that same reason even if a slower promise in the group would have eventually fulfilled successfully.

![A fast rejection still wins over a slower success](../images/js-promiserace/1789451896507-266901608.png)

*Speed alone decides the winner regardless of outcome*

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value + " failed fast")) : resolve(value), ms);
    });
}
Promise.race([delay(5, "quick failure", true), delay(30, "eventual success", false)])
    .catch((err) => console.log("the fast rejection still won:", err.message));
```

---

## 4. A Practical Use Case Adding A Timeout

A common real use of Promise.race is pairing a real asynchronous task against a separate promise that rejects after a fixed delay which effectively adds a timeout to something that has no timeout built in.

![Racing a real task against a timeout promise](../images/js-promiserace/1789451897091-622610363.png)

*Whichever finishes first decides the whole operation's outcome*

```javascript
function slowTask() {
    return new Promise((resolve) => setTimeout(() => resolve("task finished"), 30));
}
function timeout(ms) {
    return new Promise((resolve, reject) => setTimeout(() => reject(new Error("timed out")), ms));
}
Promise.race([slowTask(), timeout(10)])
    .then((result) => console.log(result))
    .catch((err) => console.log("caught:", err.message));
```

> 💡 **An Analogy For Promise.race**
> 
> Promise.race is like a foot race where only crossing the finish line first actually matters. Whoever gets there first decides the winner regardless of whether every other runner would have eventually finished too.

---

## 5. Losing Promises Keep Running Anyway

Just like Promise.all a promise that loses the race isn't actually cancelled since it keeps running to completion in the background even though its own eventual result no longer affects anything.

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => {
        console.log(value, "finished even though it lost the race");
        resolve(value);
    }, ms));
}
Promise.race([delay(5, "winner"), delay(20, "loser")])
    .then((result) => console.log("race winner:", result));
```

---

## 6. An Empty Array Never Settles

Passing an empty array to Promise.race produces a promise that stays pending forever since there's nothing at all in the group that could ever settle first.

> **Watch Out For Empty Input**
> 
> An empty array passed to Promise.race silently leaves the resulting promise pending forever with no error and no warning which can be a subtle source of a program hanging unexpectedly.

---

## 7. Racing More Than Two Promises

Promise.race works exactly the same way regardless of how many promises are passed in since only the very first one to settle out of the whole group ever actually matters.

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
Promise.race([delay(20, "third"), delay(15, "second"), delay(5, "first")])
    .then((result) => console.log("winner out of three:", result));
```

---

## 8. A Quick Reference Table

| Method | Behavior |
|---|---|
| Promise.all | waits for everything and fails fast on the first rejection |
| Promise.allSettled | waits for everything and never rejects on its own |
| Promise.race | settles with whichever promise settles first regardless of outcome |

---

## 9. Common Mistakes

- Assuming Promise.race only cares about fulfillment and ignores a fast rejection
- Forgetting a losing promise keeps running in the background instead of being cancelled
- Passing an empty array and ending up with a promise that never settles at all
- Using Promise.race when every result actually needs to be observed instead of just the first

---

## 10. Key Takeaways

- Promise.race settles as soon as any input promise settles first
- Its own outcome exactly mirrors whichever promise won whether fulfilled or rejected
- A fast rejection can win the race over a slower eventual success
- Losing promises aren't cancelled and keep running in the background regardless
- Pairing a real task against a timeout promise is a common practical use of Promise.race

