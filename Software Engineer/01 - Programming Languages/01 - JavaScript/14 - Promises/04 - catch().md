# catch

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-catch-m14

Module 11's catch covered the try catch statement used with synchronous throw and await which is a completely different piece of syntax from what this topic covers.

Promise.prototype.catch is a method on the promise itself rather than a language keyword and it exists purely as convenient shorthand for handling a rejection.

![catch is shorthand for a two argument then call](../images/js-catch-m14/1789451643434-355045970.png)

*It's a convenience method rather than its own separate mechanism*

---

## 1. Catch Is Shorthand For Then

Calling catch with a callback behaves identically to calling then with null as the first argument and that same callback as the second which is exactly what catch does internally.

> 💡 **What Is Promise Catch?**
> 
> Promise catch is a method that reacts specifically to a rejected promise. It's shorthand for calling then with only a rejection handler and exists purely to make handling failures read more clearly than writing then with a skipped first argument every time.

```javascript
Promise.reject(new Error("failed"))
    .catch((err) => console.log("caught:", err.message));
// behaves identically to
Promise.reject(new Error("failed"))
    .then(null, (err) => console.log("caught:", err.message));
```

---

## 2. Catch Catches A Rejection From Anywhere Earlier

A single catch placed at the end of a chain catches a rejection no matter which earlier link in that chain actually produced it since the rejection simply skips every then along the way.

![catch catches a rejection from any point earlier in the chain](../images/js-catch-m14/1789451644209-733024137.png)

*It doesn't matter how many then calls sit in between*

```javascript
Promise.resolve("start")
    .then((v) => v + " step one")
    .then((v) => { throw new Error("failed at step two"); })
    .then((v) => v + " step three")
    .catch((err) => console.log("caught regardless of where it failed:", err.message));
```

---

## 3. Catch Is Skipped Entirely On Success

When a promise fulfills successfully catch's callback simply never runs at all and the fulfilled value passes straight through to whatever then comes right after it.

![A successful chain never triggers catch's callback](../images/js-catch-m14/1789451644775-540297320.png)

*The fulfilled value just passes through untouched*

```javascript
Promise.resolve("all good")
    .catch((err) => console.log("this never runs"))
    .then((value) => console.log("passed straight through:", value));
```

---

## 4. A Chain Can Continue Right After Catch

Since catch returns its own new promise a then attached right after it runs normally treating whatever catch returned as a freshly fulfilled value.

![catch returns a new fulfilled promise of its own](../images/js-catch-m14/1789451645326-862459055.png)

*A then attached after it continues the chain normally*

```javascript
Promise.reject(new Error("initial failure"))
    .catch((err) => {
        console.log("recovering from:", err.message);
        return "fallback value";
    })
    .then((value) => console.log("chain continues with:", value));
```

---

## 5. An Error Thrown Inside Catch Itself Propagates Further

If the callback passed to catch itself throws a new error that new error propagates to the next catch further down the chain rather than being silently absorbed.

```javascript
Promise.reject(new Error("first failure"))
    .catch((err) => {
        throw new Error("a second failure inside the catch handler itself");
    })
    .catch((err) => console.log("caught the second failure:", err.message));
```

> 💡 **An Analogy For Promise Catch**
> 
> Promise catch is like a designated repair station further down an assembly line that only activates when a defective item actually reaches it. A perfectly fine item simply rolls past without the repair station ever engaging at all.

---

## 6. Placing Catch Too Early Can Hide Later Failures

A catch placed too early in a chain only covers rejections that happened before it which means a later then that fails afterward needs its own separate catch to actually be handled.

```javascript
Promise.resolve("start")
    .catch((err) => console.log("this catch covers nothing before it since nothing failed yet"))
    .then((v) => { throw new Error("fails after the catch already ran"); })
    .catch((err) => console.log("a second catch is needed to cover this:", err.message));
```

---

## 7. Multiple Catch Blocks Handle Different Stages

A longer chain can use more than one catch to handle different stages separately which lets an earlier failure be recovered from while a later distinct failure gets its own independent handling.

```javascript
Promise.resolve("start")
    .then((v) => { throw new Error("stage one failure"); })
    .catch((err) => {
        console.log("recovered from stage one:", err.message);
        return "recovered";
    })
    .then((v) => { throw new Error("stage two failure"); })
    .catch((err) => console.log("caught stage two separately:", err.message));
```

---

## 8. A Quick Reference Table

| Situation | What Catch Does |
|---|---|
| The chain fulfills successfully | catch's callback never runs |
| An earlier then throws or rejects | catch's callback receives that failure |
| Catch's own callback throws | the new error propagates to the next catch further down |
| A then is attached after catch | it runs normally using catch's return value |

---

## 9. Common Mistakes

- Confusing promise catch with the try catch statement covered back in Module 11
- Placing catch too early in a chain and missing a failure that happens afterward
- Assuming catch's callback runs even when the chain fulfills successfully
- Forgetting an error thrown inside catch itself still needs its own further handling

---

## 10. Key Takeaways

- catch is shorthand for then with only a rejection handler
- catch catches a rejection from any earlier point in the chain
- catch's callback is skipped entirely when the chain fulfills successfully
- A then attached after catch continues the chain using catch's return value
- An error thrown inside catch itself propagates to a further catch down the chain

