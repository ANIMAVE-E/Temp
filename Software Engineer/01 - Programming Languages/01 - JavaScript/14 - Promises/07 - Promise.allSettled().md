# Promise.allSettled

*JavaScript › Promises*

Source: https://algorithmxlr8.io/languages/javascript/module-14-promises/js-promiseallsettled

Promise.all covered in the previous topic rejects immediately the moment any single input fails which sometimes isn't actually what a program needs.

Promise.allSettled takes a different approach entirely since it always waits for every single promise to finish regardless of whether each one succeeds or fails.

![Promise.allSettled waits for every promise no matter what](../images/js-promiseallsettled/1789451833374-199057971.png)

*Success and failure are both simply outcomes it reports back*

---

## 1. What Promise.allSettled Actually Does

Promise.allSettled takes an iterable of promises and returns a single promise that always fulfills once every input has settled whether that settlement was a success or a failure.

> 💡 **What Is Promise.allSettled?**
> 
> Promise.allSettled is a static method that waits for every promise in an iterable to settle and always fulfills with an array describing each individual outcome. Unlike Promise.all it never rejects early just because one of the inputs failed.

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value + " failed")) : resolve(value), ms);
    });
}
Promise.allSettled([delay(5, "a", false), delay(5, "b", true)])
    .then((results) => console.log(results));
```

---

## 2. The Shape Of Each Result

Every entry in the results array is an object with a status field of either fulfilled or rejected along with either a value or a reason depending on which one actually happened.

![Each result reports its own status individually](../images/js-promiseallsettled/1789451834125-764938082.png)

*fulfilled entries carry a value and rejected ones carry a reason*

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value + " failed")) : resolve(value), ms);
    });
}
Promise.allSettled([delay(5, "success", false), delay(5, "failure", true)])
    .then((results) => {
        results.forEach((result) => {
            if (result.status === "fulfilled") console.log("fulfilled with:", result.value);
            else console.log("rejected with:", result.reason.message);
        });
    });
```

---

## 3. Promise.allSettled Never Rejects On Its Own

No matter how many of the individual promises fail the outer promise returned by Promise.allSettled always fulfills successfully since every failure is reported inside the results array instead of causing an outer rejection.

![The outer promise always fulfills regardless of individual failures](../images/js-promiseallsettled/1789451834693-860199830.png)

*A failure only ever shows up inside a single result object*

```javascript
Promise.allSettled([Promise.reject(new Error("only failure")), Promise.reject(new Error("another failure"))])
    .then((results) => console.log("still fulfilled overall with", results.length, "results"));
```

---

## 4. Promise.all Versus Promise.allSettled

Choosing between the two comes down to whether a single failure should stop everything immediately or whether every outcome genuinely needs to be seen regardless of individual failures.

![Promise.all fails fast while allSettled waits for everything](../images/js-promiseallsettled/1789451835240-434762530.png)

*Pick whichever behavior actually matches what the situation needs*

> 💡 **An Analogy For Promise.allSettled**
> 
> Promise.allSettled is like checking in with every runner after a race finishes regardless of whether each one actually crossed the line or dropped out along the way. Every outcome gets recorded rather than the whole report being scrapped over one dropout.

---

## 5. A Practical Use Case

Promise.allSettled fits naturally when sending several independent requests where some are allowed to fail without ruining the ability to still process whichever ones did succeed.

```javascript
function fetchResource(name, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(name + " unavailable")) : resolve(name + " data"), 5);
    });
}
Promise.allSettled([fetchResource("users", false), fetchResource("orders", true), fetchResource("products", false)])
    .then((results) => {
        let succeeded = results.filter((r) => r.status === "fulfilled").map((r) => r.value);
        console.log("successfully loaded:", succeeded);
    });
```

---

## 6. Filtering Results After Settling

Since every result carries its own status separating successes from failures afterward is a simple filter rather than needing any special handling built into Promise.allSettled itself.

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value)) : resolve(value), ms);
    });
}
Promise.allSettled([delay(5, "a", false), delay(5, "b", true), delay(5, "c", false)])
    .then((results) => {
        let failures = results.filter((r) => r.status === "rejected");
        console.log("total failures:", failures.length);
    });
```

---

## 7. Counting Successes And Failures Together

Combining a count of both outcomes in one pass gives a clear summary that's often exactly what a caller actually needs after running several independent operations together.

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value)) : resolve(value), ms);
    });
}
Promise.allSettled([delay(5, "a", false), delay(5, "b", true), delay(5, "c", true)])
    .then((results) => {
        let fulfilled = results.filter((r) => r.status === "fulfilled").length;
        let rejected = results.filter((r) => r.status === "rejected").length;
        console.log("fulfilled:", fulfilled, "rejected:", rejected);
    });
```

---

## 8. A Quick Reference Table

| Aspect | Promise.all | Promise.allSettled |
|---|---|---|
| Stops on first failure | yes it rejects immediately | no it always waits for every one |
| Result shape | an array of plain fulfilled values | an array of status objects |
| Outer promise can reject | yes on the first failure | no it always fulfills |

---

## 9. Common Mistakes

- Expecting Promise.allSettled to reject when an individual promise fails
- Forgetting to check each result's status before reading value or reason
- Reaching for Promise.all when every outcome actually needs to be observed regardless of failures
- Assuming the results array only includes the successful entries

---

## 10. Key Takeaways

- Promise.allSettled waits for every promise to settle regardless of outcome
- Each result object reports a status of either fulfilled or rejected
- The outer promise returned by Promise.allSettled never rejects on its own
- It fits naturally whenever partial failures shouldn't discard the successful results
- Filtering by status afterward separates successes from failures cleanly

