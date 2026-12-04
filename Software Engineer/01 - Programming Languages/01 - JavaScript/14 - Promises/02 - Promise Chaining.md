# Promise Chaining

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-promise-chaining

The general introduction to promises back in Module 12 showed a short chain of then calls without explaining exactly why that chain actually works.

Promise chaining works because every single call to then returns a brand new promise which means another then can be attached right after it forming as long a sequence as needed.

![then always returns a new promise of its own](../images/js-promise-chaining/1789451506419-884993255.png)

*That returned promise is exactly what makes chaining possible*

---

## 1. Why Then Can Be Chained At All

Every call to then produces a new promise representing the outcome of that specific callback which is the fundamental mechanism underlying every chain no matter how many links it eventually has.

> 💡 **What Is Promise Chaining?**
> 
> Promise chaining is linking multiple then calls together into a sequence where each one waits for the previous step to finish before running. It works because then always returns a new promise representing its own callback's outcome rather than the original promise it was called on.

```javascript
Promise.resolve("start")
    .then((value) => value + " one")
    .then((value) => value + " two")
    .then((value) => console.log(value)); // start one two
```

---

## 2. Returning A Plain Value From Then

When a then callback returns an ordinary value that isn't a promise the next link in the chain fulfills immediately with that exact value.

![A plain returned value fulfills the next promise directly](../images/js-promise-chaining/1789451507196-524888769.png)

*This is the simplest possible case in a chain*

```javascript
Promise.resolve(5)
    .then((n) => n * 2)
    .then((n) => console.log("result:", n)); // result: 10
```

---

## 3. Returning A Promise From Then

When a then callback returns another promise instead the chain automatically waits for that returned promise to settle before moving on which is exactly how a sequence of asynchronous steps stays properly ordered.

![Returning a promise makes the chain wait for it](../images/js-promise-chaining/1789451507744-531901351.png)

*Its eventual outcome becomes the next link's outcome*

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
Promise.resolve("first")
    .then((value) => delay(5, value + " then delayed"))
    .then((value) => console.log(value));
```

---

## 4. An Error Skips Straight To The Nearest Catch

Once something in a chain throws or rejects every remaining then in between is skipped entirely and execution jumps directly to the nearest catch further down the chain.

![A rejection skips every then in between](../images/js-promise-chaining/1789451508293-192022711.png)

*Only the nearest catch further down actually runs*

```javascript
Promise.resolve("start")
    .then(() => { throw new Error("something broke"); })
    .then(() => console.log("this never runs"))
    .then(() => console.log("neither does this"))
    .catch((err) => console.log("caught at the end:", err.message));
```

---

## 5. Chaining After Catch Continues Normally

A catch itself returns a new promise too which means a chain can continue with more then calls right after it and those continue running as if the earlier failure never happened.

```javascript
Promise.reject(new Error("initial failure"))
    .catch((err) => {
        console.log("handled:", err.message);
        return "recovered value";
    })
    .then((value) => console.log("chain continues with:", value));
```

> 💡 **An Analogy For Promise Chaining**
> 
> Promise chaining is like a relay race where each runner only starts once the baton from the previous runner actually arrives. A dropped baton skips straight to whichever runner is specifically responsible for picking it back up.

---

## 6. Returning Nothing From A Then Callback

A then callback that doesn't explicitly return anything passes undefined along to the next link in the chain exactly the same way any ordinary function without a return statement would.

```javascript
Promise.resolve("ignored")
    .then((value) => { console.log("received:", value); })
    .then((value) => console.log("next link got:", value)); // next link got: undefined
```

---

## 7. Chaining Versus Nesting Side By Side

Chaining then calls flatly reads far more clearly than nesting each one inside the callback of the last which is exactly the callback hell problem chaining exists to avoid entirely.

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
// flat chaining
delay(5, "a").then((v) => delay(5, v + "b")).then((v) => delay(5, v + "c")).then((v) => console.log("chained:", v));
// nested equivalent shown just for comparison
delay(5, "a").then((v) => {
    delay(5, v + "b").then((v2) => {
        delay(5, v2 + "c").then((v3) => {
            console.log("nested:", v3);
        });
    });
});
```

---

## 8. A Quick Reference Table

| What A Then Callback Returns | Effect On The Next Link |
|---|---|
| A plain value | the next promise fulfills immediately with it |
| Another promise | the chain waits for it before continuing |
| Nothing at all | the next link receives undefined |
| A thrown error | execution skips to the nearest catch further down |

---

## 9. Common Mistakes

- Forgetting to return a value or promise from inside a then callback
- Assuming a thrown error inside then stops the whole script instead of just skipping ahead
- Nesting then calls inside each other instead of chaining them flatly
- Placing catch in the middle of a chain when a later step still needs to run regardless

---

## 10. Key Takeaways

- Every call to then returns a brand new promise enabling further chaining
- Returning a plain value fulfills the next link immediately
- Returning a promise makes the chain wait for it before continuing
- A rejection skips every then in between until the nearest catch handles it
- A chain can continue with more then calls right after a catch recovers from a failure

