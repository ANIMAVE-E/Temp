# setInterval

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-setinterval

setTimeout in the previous topic runs its callback exactly once after a single delay.

setInterval builds on that same idea but keeps running its callback again and again every time the given delay passes until something explicitly tells it to stop.

![setInterval repeats its callback on a fixed delay](../images/js-setinterval/1789451377494-94223325.png)

*It keeps going until explicitly stopped*

---

## 1. Basic Syntax

setInterval takes a callback and a delay in milliseconds exactly like setTimeout but instead of running once it keeps running that same callback repeatedly.

> 💡 **What Is setInterval?**
> 
> setInterval is a function that repeatedly runs a callback every time a specified delay in milliseconds passes. Unlike setTimeout it doesn't stop after one run and will keep repeating indefinitely unless explicitly cancelled.

```javascript
let count = 0;
let id = setInterval(() => {
    count++;
    console.log("run number", count);
    if (count >= 3) clearInterval(id);
}, 5);
```

---

## 2. It Keeps Repeating Without An Explicit Stop

Unlike setTimeout which fires once and is done setInterval keeps scheduling itself again after every single run and will continue running forever unless something explicitly cancels it.

![setInterval keeps repeating on its own](../images/js-setinterval/1789451378278-324026756.png)

*Without clearInterval it never stops by itself*

---

## 3. Stopping With clearInterval

Just like setTimeout returns an id that clearTimeout can use setInterval returns its own id which clearInterval uses to stop all future repetitions immediately.

![clearInterval stops a repeating callback using its id](../images/js-setinterval/1789451378827-481324815.png)

*No further repetitions happen once it's been cleared*

```javascript
let ticks = 0;
let id = setInterval(() => {
    ticks++;
    console.log("tick", ticks);
    if (ticks === 2) {
        clearInterval(id);
        console.log("stopped after two ticks");
    }
}, 5);
```

---

## 4. Runs Can Overlap Or Drift

setInterval doesn't wait for a slow callback to finish before counting toward the next delay which means a callback that takes longer than the interval itself can end up overlapping with or drifting behind schedule.

![A slow callback can overlap with the next scheduled run](../images/js-setinterval/1789451379379-657970966.png)

*This drift is a well known limitation of setInterval*

> **Consider Nested setTimeout Instead**
> 
> A chain of setTimeout calls from the previous topic guarantees each delay only starts counting once the previous callback finishes which avoids the overlap risk setInterval carries.

---

## 5. Comparing setInterval With A setTimeout Chain

Both approaches repeat a callback but they behave differently once a single run takes longer than expected since a setTimeout chain naturally waits while setInterval keeps its own fixed schedule regardless.

```javascript
let count = 0;
function repeatWithTimeout() {
    count++;
    console.log("timeout chain run", count);
    if (count < 3) setTimeout(repeatWithTimeout, 5);
}
setTimeout(repeatWithTimeout, 5);
```

> 💡 **An Analogy For setInterval**
> 
> setInterval is like an alarm set to ring every hour regardless of whether you've finished dealing with the last one. A setTimeout chain is closer to setting the next alarm only once you're actually ready for it.

---

## 6. A Practical Use Case

setInterval fits naturally whenever something needs to happen on a steady repeating schedule such as polling a value periodically until some condition is finally met.

```javascript
let attempts = 0;
let pollId = setInterval(() => {
    attempts++;
    console.log("checking attempt", attempts);
    if (attempts >= 3) {
        console.log("condition finally met, stopping the poll");
        clearInterval(pollId);
    }
}, 5);
```

---

## 7. Passing Extra Arguments Works The Same Way

Just like setTimeout any arguments given to setInterval after the delay are passed straight through to the callback on every single repetition.

```javascript
let runs = 0;
function logGreeting(name) {
    runs++;
    console.log("hello", name, "run", runs);
    if (runs >= 2) clearInterval(id);
}
let id = setInterval(logGreeting, 5, "Maya");
```

---

## 8. A Quick Reference Table

| Function | Behavior |
|---|---|
| setTimeout | runs its callback exactly once after a delay |
| setInterval | runs its callback repeatedly every delay until stopped |
| clearTimeout | cancels a pending setTimeout callback |
| clearInterval | stops all future repetitions of a setInterval callback |

---

## 9. Common Mistakes

- Forgetting to call clearInterval and leaving a repeating callback running forever
- Assuming setInterval waits for a slow callback to finish before scheduling the next run
- Using setInterval when a setTimeout chain would avoid overlap risk more safely
- Losing track of the returned id needed to actually stop the interval later

---

## 10. Key Takeaways

- setInterval repeatedly runs a callback every time its delay passes
- It keeps running indefinitely unless clearInterval explicitly stops it
- A slow callback can overlap with or drift behind its own schedule
- A chain of setTimeout calls avoids that overlap risk by waiting for each run to finish
- setInterval fits naturally for steady repeating tasks like periodic polling

