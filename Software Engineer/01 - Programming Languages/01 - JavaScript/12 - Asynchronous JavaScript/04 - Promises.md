# Promises

*JavaScript › Asynchronous JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-promises

Callback hell in the previous topic showed exactly how nested asynchronous code becomes difficult to read and error prone as more steps are added.

A promise is JavaScript's built in solution to that problem since it represents a value that isn't ready yet and lets asynchronous steps be chained flatly instead of nested inside each other.

![A promise represents a future value](../images/js-promises/1789450524115-819013522.png)

*It eventually settles as either a success or a failure*

---

## 1. What A Promise Actually Is

A promise is an object representing the eventual result of an asynchronous operation whether that result turns out to be a success or a failure.

> 💡 **What Is A Promise?**
> 
> A promise is an object that wraps an asynchronous operation and represents its eventual outcome. It starts without a final result and later settles into either success carrying a value or failure carrying a reason for what went wrong.

```javascript
let promise = new Promise((resolve, reject) => {
    setTimeout(() => resolve("done"), 10);
});
console.log(promise); // Promise { <pending> } at this exact moment
```

---

## 2. The Three States Of A Promise

Every promise starts pending and eventually settles into exactly one of two final states which it can never leave once reached.

![pending fulfilled and rejected](../images/js-promises/1789450524863-230404480.png)

*A promise settles once and its state never changes afterward*

| State | Meaning |
|---|---|
| pending | the operation hasn't finished yet |
| fulfilled | the operation succeeded and produced a value |
| rejected | the operation failed and produced a reason |

---

## 3. Creating A Promise

The Promise constructor takes a function called the executor which receives resolve and reject and calls exactly one of them once the asynchronous work finishes.

```javascript
function delayedGreeting(name) {
    return new Promise((resolve, reject) => {
        if (!name) {
            reject(new Error("name is required"));
            return;
        }
        setTimeout(() => resolve("hello " + name), 10);
    });
}
delayedGreeting("Maya");
```

---

## 4. Responding With Then And Catch

then registers a callback that runs once a promise fulfills while catch registers one that runs once a promise rejects instead.

![then handles success and catch handles failure](../images/js-promises/1789450525415-481742568.png)

*Only one of the two ever actually runs for a given promise*

```javascript
function delayedGreeting(name) {
    return new Promise((resolve, reject) => {
        if (!name) return reject(new Error("name is required"));
        setTimeout(() => resolve("hello " + name), 10);
    });
}
delayedGreeting("Maya")
    .then((message) => console.log(message))
    .catch((err) => console.log("failed:", err.message));
delayedGreeting("")
    .then((message) => console.log(message))
    .catch((err) => console.log("failed:", err.message));
```

---

## 5. Chaining Promises Instead Of Nesting Callbacks

Each call to then returns a new promise which means multiple asynchronous steps can be linked one after another in a flat readable sequence instead of nested deeply inside each other.

![Each then links directly to the next step](../images/js-promises/1789450526013-642214167.png)

*This is the exact structure that solves callback hell*

```javascript
function step(name) {
    return new Promise((resolve) => setTimeout(() => resolve(name + " done"), 5));
}
step("one")
    .then((result1) => { console.log(result1); return step("two"); })
    .then((result2) => { console.log(result2); return step("three"); })
    .then((result3) => console.log(result3));
```

> 💡 **An Analogy For Promises**
> 
> A promise is like a tracking number for a package that hasn't arrived yet rather than the package itself. You can check on it or set up a notification for the moment it either arrives successfully or gets marked as lost.

---

## 6. A Promise Only Settles Once

Once a promise fulfills or rejects it can never change to a different state or a different value even if resolve or reject is somehow called again afterward.

```javascript
let promise = new Promise((resolve, reject) => {
    resolve("first value");
    reject(new Error("this is ignored"));
    resolve("this is also ignored");
});
promise.then((value) => console.log(value)); // first value
```

---

## 7. Promise.resolve And Promise.reject

A promise doesn't always need to wrap actual asynchronous work since Promise.resolve and Promise.reject create an already settled promise directly which is useful for keeping a function's return type consistent.

```javascript
function getCached(value) {
    if (value !== undefined) return Promise.resolve(value);
    return Promise.reject(new Error("nothing cached"));
}
getCached(42).then((v) => console.log("cached value:", v));
getCached(undefined).catch((err) => console.log("failed:", err.message));
```

---

## 8. A Quick Reference Table

| Piece | Role |
|---|---|
| new Promise(executor) | creates a promise wrapping asynchronous work |
| resolve(value) | settles the promise as fulfilled with that value |
| reject(reason) | settles the promise as rejected with that reason |
| then(onFulfilled and onRejected) | registers callbacks for either outcome |
| catch(onRejected) | shorthand for then with only a rejection handler |

---

## 9. Common Mistakes

- Forgetting to return a promise from inside a then callback breaking the chain
- Assuming a promise itself is synchronous when its result is always delivered asynchronously
- Leaving out catch entirely and letting a rejection go completely unhandled
- Calling resolve or reject more than once and expecting it to change the outcome

---

## 10. Key Takeaways

- A promise represents the eventual result of an asynchronous operation
- Every promise starts pending and settles into fulfilled or rejected exactly once
- then handles a fulfilled value while catch handles a rejection reason
- Chaining then calls replaces deeply nested callbacks with a flat readable sequence
- Promise.resolve and Promise.reject create an already settled promise directly

