# AbortController

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-abortcontroller

The fetch topic earlier in this module introduced AbortController briefly as a way to cancel a request.

This topic goes deeper into how AbortController actually works including sharing one signal across several requests and building a manual timeout pattern with it.

![AbortController creates a signal that can cancel an operation](../images/js-abortcontroller/1789455354013-163673865.png)

*Any API supporting that signal can be cancelled through it*

---

## 1. Creating A Controller And Its Signal

new AbortController creates an object whose signal property can be passed into fetch or another API supporting cancellation and whose abort method actually triggers that cancellation.

> 💡 **What Is AbortController?**
> 
> AbortController is a built in object that creates a signal representing whether an operation should be cancelled. Passing controller.signal into fetch links that request to the controller and calling controller.abort cancels it by firing the abort event on that signal.

```javascript
let controller = new AbortController();
console.log(controller.signal.aborted); // false before abort is called
controller.abort();
console.log(controller.signal.aborted); // true after abort is called
```

---

## 2. Listening For The Abort Event Directly

A signal fires its own abort event the moment abort is called which lets any code holding a reference to that signal react immediately rather than only checking the aborted property later.

![signal is passed into a cancelable API while abort triggers it](../images/js-abortcontroller/1789455354852-360538347.png)

*The abort event fires on that same signal the instant it's called*

```javascript
let controller = new AbortController();
controller.signal.addEventListener("abort", () => console.log("abort event fired"));
controller.abort();
```

---

## 3. Sharing One Signal Across Multiple Fetches

The same signal can be passed into several separate fetch calls at once and calling abort a single time cancels every single one of them together instead of needing a separate controller for each.

![One signal shared across several fetch calls](../images/js-abortcontroller/1789455355519-495692378.png)

*A single abort call cancels every one of them at once*

```javascript
let controller = new AbortController();
function simulateFetch(name, signal) {
    return new Promise((resolve, reject) => {
        signal.addEventListener("abort", () => reject(new Error(name + " was aborted")));
        setTimeout(() => resolve(name + " finished"), 1000);
    });
}
let requestOne = simulateFetch("first", controller.signal);
let requestTwo = simulateFetch("second", controller.signal);
controller.abort();
requestOne.catch((err) => console.log(err.message));
requestTwo.catch((err) => console.log(err.message));
```

---

## 4. Building A Manual Timeout Pattern

Pairing a controller with a plain setTimeout that calls abort after a fixed delay implements a request timeout since fetch has no built in timeout option of its own.

![A timer calling abort implements a manual timeout](../images/js-abortcontroller/1789455356137-77558898.png)

*fetch has no built in timeout option so this pattern fills that gap*

```javascript
function withTimeout(promiseFactory, ms) {
    let controller = new AbortController();
    let timeoutId = setTimeout(() => controller.abort(), ms);
    return promiseFactory(controller.signal).finally(() => clearTimeout(timeoutId));
}
function slowOperation(signal) {
    return new Promise((resolve, reject) => {
        signal.addEventListener("abort", () => reject(new Error("timed out")));
        setTimeout(() => resolve("completed"), 2000);
    });
}
withTimeout(slowOperation, 50).catch((err) => console.log(err.message));
```

---

## 5. Reading The abort Reason

abort accepts an optional reason argument and that same value becomes accessible through signal.reason letting code distinguish exactly why a particular operation was actually cancelled.

```javascript
let controller = new AbortController();
controller.abort(new Error("cancelled due to a newer request"));
console.log(controller.signal.reason.message);
```

> **A Default Reason Exists Too**
> 
> Calling abort with no argument at all still gives signal.reason a default AbortError value rather than leaving it undefined which means code can always safely read that property after an abort.

---

## 6. Checking A Signal Before Starting Work

signal.aborted can be checked directly before beginning a genuinely expensive operation to skip that work entirely if the operation was somehow already cancelled ahead of time.

```javascript
function runIfNotAborted(signal, work) {
    if (signal.aborted) {
        console.log("already aborted, skipping the work entirely");
        return;
    }
    work();
}
let controller = new AbortController();
controller.abort();
runIfNotAborted(controller.signal, () => console.log("this never runs"));
```

> 💡 **An Analogy For AbortController**
> 
> AbortController is like a single emergency stop button wired to several machines at once. Pressing that one button immediately signals every connected machine to stop rather than needing a separate switch for each one individually.

---

## 7. Aborting An Outdated Request

A search box that fires a new request on every keystroke commonly aborts the previous request before starting a new one which avoids an older slower response overwriting a newer more relevant result.

```javascript
let currentController = null;
function search(query) {
    if (currentController) currentController.abort();
    currentController = new AbortController();
    console.log("searching for:", query, "with a fresh controller");
}
search("java");
search("javascript"); // aborts the previous in progress search first
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| new AbortController() | creates a controller and its linked signal |
| controller.signal | passed into fetch or another cancelable API |
| controller.abort(reason) | triggers cancellation with an optional reason |
| signal.aborted and signal.reason | check whether and why cancellation happened |

---

## 9. Common Mistakes

- Creating a brand new controller for every request when one shared signal would work
- Forgetting fetch has no built in timeout and requires this manual pattern instead
- Not clearing the timeout used for an abort once the operation actually finishes first
- Assuming signal.reason is always undefined when it actually defaults to an AbortError

---

## 10. Key Takeaways

- AbortController creates a signal that can cancel an operation supporting it
- The same signal can be shared across multiple fetch calls at once
- Pairing a controller with setTimeout implements a manual request timeout
- abort accepts an optional reason recoverable through signal.reason
- signal.aborted can be checked before starting work to skip it if already cancelled

