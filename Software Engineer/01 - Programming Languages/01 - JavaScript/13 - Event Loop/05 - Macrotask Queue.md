# Macrotask Queue

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-macrotask-queue

The previous topic showed the microtask queue always draining completely before the event loop touches anything else.

The macrotask queue is that anything else since it holds callbacks from sources like timers and only ever gets a single item processed before the event loop checks the microtask queue all over again.

![A finished timer's callback joins the macrotask queue](../images/js-macrotask-queue/1789451077180-439234064.png)

*It waits until every microtask is fully drained first*

---

## 1. What The Macrotask Queue Actually Is

The macrotask queue holds callbacks from sources like timers and I O operations and unlike the microtask queue only one item from it runs per full cycle of the event loop.

> 💡 **What Is The Macrotask Queue?**
> 
> The macrotask queue is a lower priority queue holding callbacks scheduled by timers I O completion and similar sources. The event loop always fully drains the microtask queue first and then runs exactly one macrotask before checking microtasks again.

---

## 2. Microtasks Still Take Priority

Every single macrotask waits behind the entire microtask queue since the event loop's rule never changes regardless of how many macrotasks happen to already be waiting.

![Microtasks always drain completely before any macrotask runs](../images/js-macrotask-queue/1789451077996-416375977.png)

*This priority never changes no matter how many macrotasks are waiting*

```javascript
setTimeout(() => console.log("macrotask"), 0);
Promise.resolve().then(() => console.log("microtask"));
console.log("synchronous");
// logs synchronous then microtask then macrotask
```

---

## 3. Only One Macrotask Runs Per Cycle

Even with several macrotasks already waiting the event loop only pulls exactly one of them off the queue before it goes back and checks the microtask queue all over again.

![Exactly one macrotask runs before microtasks are rechecked](../images/js-macrotask-queue/1789451078596-968135706.png)

*This keeps microtasks from ever piling up behind a burst of macrotasks*

```javascript
setTimeout(() => console.log("first macrotask"), 0);
setTimeout(() => console.log("second macrotask"), 0);
Promise.resolve().then(() => console.log("a microtask scheduled once"));
// logs a microtask scheduled once then first macrotask then second macrotask
```

---

## 4. A New Microtask Can Squeeze In Between Macrotasks

Because the event loop rechecks the microtask queue after every single macrotask a promise scheduled inside one macrotask's callback still runs before the next macrotask even starts.

```javascript
setTimeout(() => {
    console.log("first macrotask");
    Promise.resolve().then(() => console.log("microtask scheduled inside it"));
}, 0);
setTimeout(() => console.log("second macrotask"), 0);
// logs first macrotask then microtask scheduled inside it then second macrotask
```

---

## 5. Common Sources Of Macrotasks

Timers are the most common macrotask source covered so far in this course but I O completion and user interface events in a browser land in this same lower priority queue as well.

![Timers I O and UI events all schedule macrotasks](../images/js-macrotask-queue/1789451079165-598183276.png)

*Each one waits behind the microtask queue the same way*

| Source | Example |
|---|---|
| Timers | setTimeout and setInterval |
| I O completion | fs.readFile finishing in Node |
| UI events | a click or keypress handler in a browser |

> 💡 **An Analogy For Macrotasks**
> 
> The macrotask queue is like a regular line at a counter that only moves forward by exactly one person at a time and every time someone new joins the priority line ahead of it that priority line clears out completely first.

---

## 6. Macrotasks Are Ordered By When They Become Ready

Two timers with different delays generally enter the macrotask queue in the order their delays expire which means a shorter delay usually results in an earlier turn even though both were scheduled together.

```javascript
setTimeout(() => console.log("shorter delay"), 5);
setTimeout(() => console.log("longer delay"), 20);
// logs shorter delay before longer delay since it becomes ready first
```

---

## 7. Why This Two Tier System Exists

Giving microtasks strict priority over macrotasks lets a promise chain finish reacting to its own results immediately rather than being interleaved unpredictably with unrelated timer or I O callbacks.

- A promise chain can finish fully before any outside macrotask interrupts it
- Application state stays more predictable since related microtasks resolve together
- Macrotasks like timers still get a fair guaranteed turn between microtask batches

---

## 8. A Quick Reference Table

| Aspect | Microtask Queue | Macrotask Queue |
|---|---|---|
| Priority | always runs first | runs only after microtasks fully drain |
| Items per cycle | every waiting microtask | exactly one macrotask |
| Common sources | promises and queueMicrotask | timers and I O completion |

---

## 9. Common Mistakes

- Assuming several waiting timers all run back to back without microtasks interleaving
- Forgetting the event loop only takes exactly one macrotask per cycle
- Expecting a macrotask to run before a microtask scheduled earlier in the same code
- Confusing I O completion callbacks with the microtask queue since both feel similarly asynchronous

---

## 10. Key Takeaways

- The macrotask queue holds callbacks from timers and I O completion among other sources
- The event loop always fully drains microtasks before touching a macrotask
- Only one macrotask runs per full cycle of the event loop
- Microtasks are rechecked after every single macrotask finishes
- This two tier priority system explains ordering that otherwise looks unpredictable

