# Event Loop

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-event-loop

The call stack runs synchronous code and Web APIs handle things like timers off to the side but neither one alone explains how a finished timer's callback actually gets back onto the stack.

The event loop is the piece that connects them since it constantly checks whether the stack is empty and if so moves the next waiting callback onto it to run.

![The event loop connects the stack Web APIs and queued callbacks](../images/js-event-loop/1789450944064-905163378.png)

*It's the mechanism that makes asynchronous code actually run*

---

## 1. What The Event Loop Actually Does

The event loop repeatedly checks whether the call stack is completely empty and the moment it is takes the next callback waiting in line and pushes it onto the stack to run.

> 💡 **What Is The Event Loop?**
> 
> The event loop is the process that continuously checks whether the call stack is empty and moves the next queued callback onto it when it is. It's the exact mechanism that lets a finished Web API task like a timer or network response actually run its callback.

---

## 2. The Core Check It Performs

On every single cycle the event loop asks one simple question whether the call stack currently has anything on it and only acts once the answer is no.

![The event loop's core check happens over and over](../images/js-event-loop/1789450944842-739231830.png)

*It only moves work onto the stack once the stack is empty*

---

## 3. Synchronous Code Always Runs First

Because the event loop waits for an empty stack every synchronous statement in a script finishes completely before even the very first queued callback gets a chance to run.

![The event loop only checks once nothing else is running](../images/js-event-loop/1789450945460-46993177.png)

*This is why synchronous code always finishes first*

```javascript
console.log("first");
setTimeout(() => console.log("third"), 0);
console.log("second");
// logs first then second then third regardless of the zero delay
```

---

## 4. Why A Zero Delay Still Runs Last

A setTimeout with a delay of zero doesn't run immediately since its callback still has to wait its turn in the queue until every synchronous line currently running has fully finished.

![Zero delay still means waiting for the stack to clear](../images/js-event-loop/1789450946012-947757037.png)

*The callback runs only after all synchronous code has finished*

```javascript
function slowSyncWork() {
    let total = 0;
    for (let i = 0; i < 1e6; i++) total += i;
    return total;
}
setTimeout(() => console.log("callback finally runs"), 0);
console.log(slowSyncWork()); // this fully finishes before the callback gets a turn
```

---

## 5. Watching Multiple Timers In Order

Once the stack is empty the event loop moves callbacks over roughly in the order their timers actually finished which usually but not strictly always matches the order the delays would suggest.

```javascript
console.log("start");
setTimeout(() => console.log("second timer"), 10);
setTimeout(() => console.log("first timer"), 5);
console.log("end");
// logs start then end then first timer then second timer
```

---

## 6. A Simple Mental Model

Picturing three separate pieces working together makes the whole system click since the call stack runs code the Web APIs handle waiting and the event loop is simply the piece moving finished work back onto the stack.

- The call stack runs whatever JavaScript code is currently executing
- Web APIs handle things like timers and network requests outside the engine
- A queue holds callbacks whose Web API task has already finished
- The event loop moves the next queued callback onto the stack once it's empty

> 💡 **An Analogy For The Event Loop**
> 
> The event loop is like a host checking a waiting room and calling in the next guest only once the previous guest has completely finished their appointment. Nobody skips ahead and nobody is called in while someone else is still being seen.

---

## 7. Promises Get Priority Over Timers

Not every queued callback waits in the exact same line since a resolved promise's callback runs before a timer's callback even if that timer's delay technically expired first and the very next two topics explore this distinction in detail.

```javascript
console.log("start");
setTimeout(() => console.log("timer callback"), 0);
Promise.resolve().then(() => console.log("promise callback"));
console.log("end");
// logs start then end then promise callback then timer callback
```

---

## 8. A Quick Reference Table

| Piece | Responsibility |
|---|---|
| Call stack | runs whatever code is currently executing |
| Web APIs or Node APIs | handle waiting on timers network requests and similar tasks |
| Callback queue | holds finished callbacks waiting for their turn |
| Event loop | moves the next queued callback onto the stack once it's empty |

---

## 9. Common Mistakes

- Expecting a zero delay setTimeout to run before synchronous code finishes
- Assuming timer callbacks run at the exact moment their delay expires
- Forgetting a long synchronous task delays every queued callback behind it
- Believing the event loop itself executes JavaScript rather than just scheduling it

---

## 10. Key Takeaways

- The event loop moves queued callbacks onto the call stack once it's empty
- Synchronous code always finishes before any queued callback gets a turn
- A zero delay timer still waits for the stack to clear before running
- The event loop's job is scheduling rather than executing JavaScript itself
- Understanding this mechanism explains exactly why asynchronous ordering works the way it does

