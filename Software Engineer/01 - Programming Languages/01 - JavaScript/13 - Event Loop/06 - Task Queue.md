# Task Queue

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-task-queue

The previous two topics described the macrotask queue as a single line of waiting callbacks which is accurate at a conceptual level but simplifies what actually happens inside Node.

Node's real event loop runs through several distinct phases and each phase has its own dedicated task queue rather than one single unified line.

![Node's event loop actually has several distinct phases](../images/js-task-queue/1789451145417-9159949.png)

*Each phase processes its own dedicated queue of tasks*

---

## 1. Why Node's Task Queue Isn't Just One Queue

Node is built on a library called libuv which organizes different kinds of asynchronous work into separate phases so that similar tasks are grouped and processed together in a predictable order.

> 💡 **What Is The Task Queue System?**
> 
> Node's task queue system is a set of distinct phases that its event loop cycles through repeatedly. Timers pending I O callbacks and close callbacks each have their own dedicated queue rather than sharing one single generic macrotask queue.

---

## 2. The Main Phases In Order

Node's event loop moves through a fixed sequence of phases on every single cycle and each phase only processes the tasks that specifically belong to it before moving on to the next.

![Timers pending callbacks poll check and close callbacks](../images/js-task-queue/1789451146212-706092882.png)

*The loop cycles through these phases repeatedly in this order*

| Phase | What Runs There |
|---|---|
| Timers | callbacks from setTimeout and setInterval whose time has passed |
| Pending callbacks | certain system level callbacks deferred from the previous cycle |
| Poll | retrieving new I O events and running most I O callbacks |
| Check | callbacks scheduled with setImmediate |
| Close callbacks | cleanup callbacks like a socket's close event |

---

## 3. Microtasks Drain Between Every Single Callback

Regardless of which phase is currently active Node still fully drains the microtask queue after every individual callback finishes not just once per phase or once per full cycle.

![Microtasks drain after each individual callback](../images/js-task-queue/1789451146797-966453941.png)

*This happens constantly throughout every phase not just between phases*

```javascript
const fs = require("fs");
fs.readFile(__filename, () => {
    console.log("I O callback in the poll phase");
    Promise.resolve().then(() => console.log("microtask drains right after it"));
});
```

---

## 4. setTimeout Versus setImmediate

setTimeout with a zero delay belongs to the timers phase while setImmediate belongs to the check phase and their exact relative order at the very top level of a script isn't strictly guaranteed.

![setTimeout and setImmediate belong to different phases entirely](../images/js-task-queue/1789451147364-505726190.png)

*Their order at the top level can vary between runs*

```javascript
setImmediate(() => console.log("setImmediate runs in the check phase"));
setTimeout(() => console.log("setTimeout runs in the timers phase"), 0);
```

> **Order Inside I O Is More Predictable**
> 
> Inside an I O callback specifically setImmediate always runs before a zero delay setTimeout since the poll phase leads directly into check before it ever reaches timers again.

---

## 5. Why This Level Of Detail Matters For Backend Work

Understanding these phases explains real behavior seen in server code such as why a large burst of I O callbacks can delay a pending timer or why setImmediate is sometimes preferred specifically for deferring work until right after I O finishes.

- A flood of I O callbacks in the poll phase can delay when the loop reaches timers again
- setImmediate is commonly used to run something right after the current I O operation completes
- Understanding phases helps explain timing behavior that a single generic queue model can't fully capture

> 💡 **An Analogy For Node's Task Queue**
> 
> Node's phased task queue is like a factory floor with separate stations each handling a specific kind of work rather than one single line processing everything in whatever order it happened to arrive. Work still flows through in a predictable cycle station by station.

---

## 6. The Idle Prepare Phase Most Code Never Touches

Node also has an internal idle and prepare phase used only by the runtime itself between close callbacks and polling which application code never schedules anything into directly.

```javascript
console.log("ordinary application code never targets the idle prepare phase directly");
```

---

## 7. process.nextTick Runs Even Before Microtasks

Node adds one more queue on top of everything covered so far since process.nextTick callbacks run before the microtask queue is even checked making it the highest priority queue in the entire system.

```javascript
Promise.resolve().then(() => console.log("microtask"));
process.nextTick(() => console.log("nextTick runs first"));
console.log("synchronous");
// logs synchronous then nextTick runs first then microtask
```

---

## 8. A Quick Reference Table

| Concept | Level Of Detail |
|---|---|
| Macrotask queue | the simplified browser style single queue model |
| Node's task queue phases | the more precise libuv model with several distinct phases |
| Microtask queue | drains after every individual callback regardless of phase |

---

## 9. Common Mistakes

- Assuming Node's event loop is literally just one single macrotask queue
- Expecting setTimeout with zero delay and setImmediate to always run in a fixed order
- Forgetting microtasks drain after every callback rather than only once per phase
- Ignoring that a poll phase full of I O work can delay pending timers

---

## 10. Key Takeaways

- Node's event loop cycles through several distinct phases each with its own task queue
- Timers pending callbacks poll check and close callbacks are the main phases
- Microtasks drain completely after every single callback regardless of the current phase
- setTimeout belongs to the timers phase while setImmediate belongs to the check phase
- This phased model explains backend timing behavior more precisely than a single queue

