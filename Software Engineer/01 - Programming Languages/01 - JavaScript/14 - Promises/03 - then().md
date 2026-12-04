# then

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-then

Every example of then across the last two modules used it with a single callback for handling a fulfilled value.

then actually accepts a second callback too and this topic looks specifically at the full shape of then and exactly how it behaves in every situation.

![then accepts two separate callbacks](../images/js-then/1789451581588-943589637.png)

*One for a fulfilled value and one for a rejection reason*

---

## 1. The Full Signature Of Then

then takes two optional callbacks where the first runs if the promise fulfills and the second runs if the promise rejects instead.

> 💡 **What Is Then?**
> 
> then is the method used to react to a promise's outcome. It accepts an onFulfilled callback for a successful value and an optional onRejected callback for a failure reason and is the single most fundamental way to observe what a promise eventually does.

```javascript
Promise.resolve("success")
    .then(
        (value) => console.log("fulfilled:", value),
        (err) => console.log("rejected:", err.message)
    );
```

---

## 2. Then's Second Argument Versus A Separate Catch

Passing a rejection handler as then's second argument only catches a rejection from the original promise itself while a catch attached afterward also catches any error thrown inside the first callback.

![then's second argument has a narrower reach than catch](../images/js-then/1789451582411-177550441.png)

*catch attached afterward also covers errors from the first callback*

```javascript
Promise.resolve("value")
    .then(
        (value) => { throw new Error("thrown inside the fulfilled callback"); },
        (err) => console.log("this never runs since the promise itself fulfilled")
    )
    .catch((err) => console.log("caught by catch instead:", err.message));
```

---

## 3. Calling Then Multiple Times On The Same Promise

Attaching then more than once to the exact same promise schedules each callback independently and every single one receives the same fulfilled value once that promise settles.

![Multiple then calls on one promise each run independently](../images/js-then/1789451582959-401898232.png)

*Every one receives the same eventual outcome*

```javascript
let promise = Promise.resolve("shared value");
promise.then((v) => console.log("first listener:", v));
promise.then((v) => console.log("second listener:", v));
promise.then((v) => console.log("third listener:", v));
```

---

## 4. Then Without An OnRejected Callback Doesn't Catch

A then call with only its first callback provides no handling for a rejection at all and that rejection simply keeps propagating down the chain looking for the nearest catch or a two argument then further along.

![A rejection passes straight through a then with no second callback](../images/js-then/1789451583510-333131208.png)

*It keeps looking for a handler further down the chain*

```javascript
Promise.reject(new Error("failure"))
    .then((value) => console.log("this never runs"))
    .catch((err) => console.log("caught further down:", err.message));
```

> 💡 **An Analogy For Then**
> 
> then is like giving someone two envelopes labeled good news and bad news ahead of time. Whichever one actually applies gets opened and read while the other stays sealed and unused entirely.

---

## 5. Then Runs Its Callback As A Microtask

Consistent with what the event loop module covered a then callback never runs synchronously even when called on an already settled promise since it always defers to the microtask queue.

```javascript
console.log("before");
Promise.resolve("value").then((v) => console.log("then callback:", v));
console.log("after");
// logs before then after then the then callback
```

---

## 6. Then Works Identically On A Rejected Promise Chain

A rejected promise with a two argument then call still routes correctly to the second callback exactly the same way a fulfilled one routes to the first.

```javascript
Promise.reject(new Error("rejected up front"))
    .then(
        (value) => console.log("this never runs"),
        (err) => console.log("second callback handles it:", err.message)
    );
```

---

## 7. Omitting The First Argument

Passing null or undefined as then's first argument while still providing a rejection handler is technically valid and effectively behaves like a catch attached at that exact point in the chain.

```javascript
Promise.reject(new Error("only handling rejection here"))
    .then(null, (err) => console.log("handled with a skipped first argument:", err.message));
```

---

## 8. A Quick Reference Table

| Usage | Behavior |
|---|---|
| then(onFulfilled) | handles a fulfilled value only |
| then(onFulfilled and onRejected) | handles both outcomes in one call |
| Calling then multiple times | each call is scheduled independently |
| then with no rejection handler | a rejection simply passes through to the next handler |

---

## 9. Common Mistakes

- Assuming then's second argument catches errors thrown inside the first callback
- Forgetting a then with only onFulfilled provides no rejection handling at all
- Expecting multiple then calls on one promise to somehow interfere with each other
- Believing then ever runs its callback synchronously even on an already settled promise

---

## 10. Key Takeaways

- then accepts an onFulfilled callback and an optional onRejected callback
- then's second argument only catches the original promise's own rejection
- A separate catch afterward also catches errors thrown inside then's first callback
- Multiple then calls on the same promise each run independently
- A then callback always defers to the microtask queue regardless of promise state

