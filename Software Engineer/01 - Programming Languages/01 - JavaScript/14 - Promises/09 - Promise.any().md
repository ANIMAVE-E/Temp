# Promise.any

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-promiseany

Promise.race in the previous topic settles with whichever promise finishes first even if that first one happens to be a rejection.

Promise.any behaves differently since it specifically waits for the first fulfillment and simply ignores rejections along the way unless every single input ends up rejecting.

![Promise.any waits specifically for the first success](../images/js-promiseany/1789451960355-482469617.png)

*Individual rejections are ignored as long as something else fulfills*

---

## 1. What Promise.any Actually Does

Promise.any takes an iterable of promises and returns a new promise that fulfills as soon as any single one of them fulfills regardless of how many others might reject along the way.

> 💡 **What Is Promise.any?**
> 
> Promise.any is a static method that fulfills as soon as any one of its input promises fulfills. It ignores individual rejections entirely and only itself rejects if every single input promise ends up rejecting with none of them ever succeeding.

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value + " failed")) : resolve(value), ms);
    });
}
Promise.any([delay(5, "fails fast", true), delay(20, "eventually succeeds", false)])
    .then((result) => console.log("first success:", result));
```

---

## 2. Rejections Are Simply Ignored

A fast rejection doesn't stop Promise.any from continuing to wait since it keeps going until it finds a fulfillment or genuinely runs out of promises to wait on.

![A fast rejection doesn't end the search early](../images/js-promiseany/1789451961112-774050867.png)

*Promise.any keeps waiting for an actual success instead*

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value)) : resolve(value), ms);
    });
}
Promise.any([delay(5, "quick failure", true), delay(10, "another failure", true), delay(15, "finally a success", false)])
    .then((result) => console.log("won despite earlier failures:", result));
```

---

## 3. Rejecting Only When Everything Fails

Promise.any itself only rejects when every single input promise has rejected and when that happens it rejects with a special AggregateError object bundling every individual failure reason together.

![Every input failing is the only way Promise.any itself fails](../images/js-promiseany/1789451961695-754907785.png)

*The resulting AggregateError contains every individual reason*

```javascript
function delay(ms, value) {
    return new Promise((resolve, reject) => setTimeout(() => reject(new Error(value + " failed")), ms));
}
Promise.any([delay(5, "first"), delay(10, "second")])
    .catch((err) => {
        console.log(err.name); // AggregateError
        console.log(err.errors.map((e) => e.message));
    });
```

---

## 4. Promise.any Versus Promise.race

The key difference is that Promise.race cares only about speed regardless of outcome while Promise.any specifically waits for an actual success and treats a fast rejection as something to skip past entirely.

![race cares about speed while any cares about success specifically](../images/js-promiseany/1789451962297-204993272.png)

*Choosing between them depends on whether a fast failure should count as a winner*

> 💡 **An Analogy For Promise.any**
> 
> Promise.any is like trying several unlocked doors at once and only caring about the first one that actually opens. A door that turns out to be locked is simply skipped rather than ending the search entirely.

---

## 5. A Practical Use Case

Promise.any fits naturally when trying several redundant sources for the same data where any single successful source is good enough and the others failing shouldn't matter at all.

```javascript
function fetchFromMirror(name, shouldFail, ms) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(name + " unreachable")) : resolve(name + " responded"), ms);
    });
}
Promise.any([
    fetchFromMirror("mirror one", true, 5),
    fetchFromMirror("mirror two", false, 10),
    fetchFromMirror("mirror three", false, 20),
])
    .then((result) => console.log("first mirror to respond:", result));
```

---

## 6. An Empty Array Rejects Immediately

Passing an empty array to Promise.any rejects right away with an AggregateError since there's nothing at all that could ever possibly fulfill.

> **Empty Input Behaves Differently From Promise.race**
> 
> An empty array passed to Promise.race leaves the result pending forever while the same empty array passed to Promise.any rejects immediately since there's no possible fulfillment to wait for.

---

## 7. Comparing All Four Combinator Methods Together

Having covered Promise.all Promise.allSettled Promise.race and Promise.any across this module seeing all four side by side makes clear exactly which one fits which situation.

| Method | When It Settles | What It Needs |
|---|---|---|
| Promise.all | on the first rejection or once everything fulfills | every input to succeed |
| Promise.allSettled | once every input has settled either way | nothing to succeed at all |
| Promise.race | as soon as anything settles first | speed regardless of outcome |
| Promise.any | as soon as anything fulfills first | at least one success eventually |

---

## 8. A Quick Reference Table

| Method | Winning Condition |
|---|---|
| Promise.race | the first promise to settle regardless of outcome |
| Promise.any | the first promise to fulfill specifically ignoring rejections |
| Promise.any with all rejections | rejects with an AggregateError bundling every reason |

---

## 9. Common Mistakes

- Confusing Promise.any with Promise.race since they sound similar but behave differently
- Forgetting an AggregateError's individual reasons live inside its errors property
- Assuming an empty array behaves the same way for both Promise.race and Promise.any
- Using Promise.any when a fast rejection genuinely should end the whole operation

---

## 10. Key Takeaways

- Promise.any fulfills as soon as any single input promise fulfills
- Individual rejections are simply ignored as long as something else eventually succeeds
- It only rejects when every single input promise has rejected
- That rejection carries an AggregateError bundling every individual failure reason
- It fits naturally for trying redundant sources where any single success is good enough

