# Microtask Queue

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-microtask-queue

The previous topic ended by showing a resolved promise's callback running before a timer's callback even when both were scheduled around the same moment.

The microtask queue is exactly why since promise callbacks go into this special queue which the event loop always fully empties before touching anything scheduled by a timer.

![A settled promise's callback joins the microtask queue](../images/js-microtask-queue/1789451003448-759655520.png)

*This queue is drained before the event loop moves on*

---

## 1. What The Microtask Queue Actually Is

The microtask queue is a separate line of scheduled callbacks that the event loop always processes completely before it ever looks at a timer or any other queued task.

> 💡 **What Is The Microtask Queue?**
> 
> The microtask queue holds callbacks scheduled by promises and a few similar sources. Once the call stack becomes empty the event loop runs every single microtask currently waiting before it allows anything else like a timer callback to run.

---

## 2. Microtasks Always Run Before The Next Macrotask

Whenever the call stack empties the event loop's very first move is draining the entire microtask queue and only after that queue is completely empty does it move on to something like a timer.

![Microtasks always get priority once the stack is empty](../images/js-microtask-queue/1789451004213-516576947.png)

*A macrotask like a timer callback waits until they're all done*

```javascript
console.log("start");
setTimeout(() => console.log("timer"), 0);
Promise.resolve().then(() => console.log("microtask"));
console.log("end");
// logs start then end then microtask then timer
```

---

## 3. The Queue Is Fully Drained Each Time

Even a new microtask scheduled while the queue is currently being processed still runs before the event loop moves on which means the queue keeps emptying until nothing new is left to add.

![A microtask added during draining still runs in that same pass](../images/js-microtask-queue/1789451004797-942073073.png)

*The event loop only moves on once truly nothing remains*

```javascript
Promise.resolve().then(() => {
    console.log("first microtask");
    Promise.resolve().then(() => console.log("added during draining"));
});
Promise.resolve().then(() => console.log("second microtask"));
setTimeout(() => console.log("timer runs only after all of that"), 0);
```

---

## 4. Common Sources Of Microtasks

Promises are by far the most common source of microtasks but a couple of other mechanisms schedule work into this same queue as well.

![Several different features all schedule real microtasks](../images/js-microtask-queue/1789451005397-331271664.png)

*Each one lands in the exact same priority queue*

| Source | Example |
|---|---|
| Promise then catch finally | any callback attached to a settled promise |
| queueMicrotask | scheduling a callback directly without a promise at all |
| async function continuations | the code after an await resumes as a microtask |

---

## 5. Async Await Continuations Are Microtasks Too

The code following an await inside an async function resumes as a microtask which is exactly why it behaves the same way a then callback would in terms of priority against timers.

```javascript
async function run() {
    console.log("before await");
    await null;
    console.log("after await runs as a microtask");
}
run();
console.log("synchronous code after calling run");
// logs before await then synchronous code after calling run then after await runs as a microtask
```

> 💡 **An Analogy For Microtasks**
> 
> The microtask queue is like a short priority line at a counter that always gets served completely before the counter moves on to the regular line. Even someone joining that priority line at the last second still gets seen before the regular line resumes.

---

## 6. Using queueMicrotask Directly

queueMicrotask schedules a plain callback into the exact same microtask queue without needing to create or resolve a promise at all which is occasionally useful for deferring work by just one small step.

```javascript
console.log("first");
queueMicrotask(() => console.log("scheduled directly as a microtask"));
console.log("second");
// logs first then second then the scheduled microtask
```

---

## 7. A Long Microtask Chain Can Starve Timers

Since the event loop refuses to move on until the microtask queue is fully empty a chain of promises that keeps scheduling more of itself can delay a timer for far longer than its own delay would suggest.

```javascript
let count = 0;
function chain() {
    Promise.resolve().then(() => {
        count++;
        if (count < 5) chain();
        else console.log("microtask chain finally finished after", count);
    });
}
chain();
setTimeout(() => console.log("timer had to wait for the whole chain"), 0);
```

---

## 8. A Quick Reference Table

| Feature | Queue |
|---|---|
| Promise then catch finally | microtask queue |
| queueMicrotask | microtask queue |
| async function continuation after await | microtask queue |
| setTimeout and setInterval | macrotask queue covered in the next topic |

---

## 9. Common Mistakes

- Assuming a promise callback and a timer callback run in the order they were scheduled
- Forgetting a microtask added during draining still runs before the next macrotask
- Chaining an unbounded number of microtasks and accidentally starving timers entirely
- Confusing an async function's await continuation with a regular synchronous return

---

## 10. Key Takeaways

- The microtask queue holds callbacks scheduled mainly by promises
- The event loop always fully drains the microtask queue before moving to a macrotask
- A microtask scheduled during draining still runs before that draining pass ends
- An async function's code after await resumes as a microtask
- queueMicrotask schedules a plain callback into this same priority queue directly

