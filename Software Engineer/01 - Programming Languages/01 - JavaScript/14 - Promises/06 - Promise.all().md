# Promise.all

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-promiseall

The parallel execution topic back in Module 12 showed Promise.all letting several tasks run together instead of one after another.

This topic looks specifically at Promise.all's exact API surface since a few of its details around ordering empty arrays and non promise values matter for using it correctly.

![Promise.all combines many promises into one](../images/js-promiseall/1789451770806-414444584.png)

*That combined promise represents every input together*

---

## 1. The Exact Signature

Promise.all accepts an iterable of promises most commonly an array and returns a single new promise representing the combined outcome of every one of them.

> 💡 **What Is Promise.all?**
> 
> Promise.all is a static method that takes an iterable of promises and returns one new promise. That new promise fulfills with an array of every result once all the inputs fulfill or rejects immediately with the reason from whichever input rejects first.

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
Promise.all([delay(5, "a"), delay(5, "b"), delay(5, "c")])
    .then((results) => console.log(results));
```

---

## 2. Results Preserve Input Order

The array Promise.all resolves with always matches the exact order of the input promises regardless of which one actually finished first while running.

![The results array mirrors input order not completion order](../images/js-promiseall/1789451771609-508127149.png)

*This holds true no matter how long each individual task takes*

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
Promise.all([delay(30, "slow"), delay(5, "fast")])
    .then((results) => console.log(results)); // ["slow", "fast"] even though fast finishes first
```

---

## 3. An Empty Array Resolves Immediately

Passing an empty array to Promise.all resolves right away with an empty results array since there's nothing at all to wait on.

![An empty input resolves immediately with an empty array](../images/js-promiseall/1789451772194-846072696.png)

*There's nothing to wait for so nothing delays the result*

```javascript
Promise.all([]).then((results) => console.log("resolved immediately:", results)); // []
```

---

## 4. Mixing In Plain Non Promise Values

Promise.all doesn't require every element to actually be a promise since a plain value is treated exactly as if it were already resolved.

![A plain value behaves like an already resolved promise](../images/js-promiseall/1789451772743-198775817.png)

*This lets Promise.all mix real promises with ordinary values freely*

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
Promise.all([delay(5, "async value"), "plain value", 42])
    .then((results) => console.log(results));
```

---

## 5. The First Rejection Wins Immediately

The moment any single input promise rejects Promise.all itself rejects right away with that exact reason without waiting for the other still running promises to finish first.

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value + " failed")) : resolve(value), ms);
    });
}
Promise.all([delay(30, "slow", false), delay(5, "fast", true)])
    .catch((err) => console.log("rejected immediately with:", err.message));
```

> 💡 **An Analogy For Promise.all**
> 
> Promise.all is like waiting for every guest at a dinner party to arrive before serving the meal. If even one guest cancels entirely the whole plan falls through right then rather than waiting to see if everyone else still shows up.

---

## 6. Other Still Running Promises Aren't Cancelled

A rejection ending Promise.all early doesn't actually stop the other promises from continuing to run in the background since JavaScript has no built in way to cancel a promise once it's already started.

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (shouldFail) reject(new Error(value + " failed"));
            else { console.log(value, "still finished even though Promise.all already rejected"); resolve(value); }
        }, ms);
    });
}
Promise.all([delay(5, "fast fail", true), delay(20, "slow success", false)])
    .catch((err) => console.log("caught right away:", err.message));
```

---

## 7. Promise.all Versus Sequential Awaiting Revisited

Promise.all fits naturally whenever every result is genuinely needed together such as loading several independent pieces of a page at once rather than one screen waiting behind another for no real reason.

```javascript
function loadPiece(name, ms) {
    return new Promise((resolve) => setTimeout(() => resolve(name + " loaded"), ms));
}
async function loadPage() {
    let [header, sidebar, content] = await Promise.all([
        loadPiece("header", 5),
        loadPiece("sidebar", 5),
        loadPiece("content", 5),
    ]);
    console.log(header, sidebar, content);
}
loadPage();
```

---

## 8. A Quick Reference Table

| Input | Result |
|---|---|
| All promises fulfill | one fulfilled promise with an array of every result in order |
| Any single promise rejects | immediate rejection with that promise's own reason |
| An empty array | resolves immediately with an empty array |
| A mix of promises and plain values | plain values are treated as already resolved |

---

## 9. Common Mistakes

- Assuming the results array reflects completion order instead of input order
- Expecting Promise.all to cancel other still running promises after a rejection
- Forgetting an empty array input resolves immediately with an empty array
- Passing a non iterable value instead of an actual array or similar iterable

---

## 10. Key Takeaways

- Promise.all combines many promises into a single new promise
- Its results array always matches the input order not completion order
- It rejects immediately the moment any single input promise rejects
- Other still running promises are never automatically cancelled after that rejection
- A plain non promise value in the input is treated as already resolved

