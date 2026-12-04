# Web Workers

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-web-workers-m25

Debouncing and throttling both managed how often an expensive function runs without changing where that function actually executes.

A worker changes exactly that by moving an expensive computation off the main thread entirely so it can run in the background without ever freezing everything else.

![A worker moves an expensive computation off the main thread entirely](../images/js-web-workers-m25/1789586002352-523712619.png)

*This keeps the main thread free to keep responding the whole time*

---

## 1. Why The Main Thread Blocks

JavaScript runs on a single main thread by default which means one long running synchronous computation freezes every single other thing that thread would otherwise be doing.

![JavaScript runs on a single main thread by default](../images/js-web-workers-m25/1789586003541-453235517.png)

*A long computation on that thread freezes everything else until it finishes*

```javascript
function blockingWork() {
    let total = 0;
    for (let i = 0; i < 1000000; i++) {
        total += i;
    }
    return total;
}
console.log(blockingWork() > 0);
```

---

## 2. Node's worker_threads Module

Node ships a worker_threads module offering the exact same core idea a browser's Worker provides running real JavaScript on a genuinely separate thread.

```javascript
let { Worker, isMainThread } = require("worker_threads");
console.log(typeof Worker);
console.log(isMainThread);
```

---

## 3. Running A Real Computation On A Worker Thread

A worker runs its own separate script entirely communicating back to the main thread through message events rather than sharing any function calls directly.

```javascript
let { Worker } = require("worker_threads");
let fs = require("fs");
let path = require("path");
let workerCode = `
const { parentPort } = require("worker_threads");
let total = 0;
for (let i = 0; i < 100000; i++) { total += i; }
parentPort.postMessage(total);
`;
let workerPath = path.join(__dirname, "worker.js");
fs.writeFileSync(workerPath, workerCode);
let worker = new Worker(workerPath);
worker.on("message", (result) => {
    console.log(result > 0);
    fs.unlinkSync(workerPath);
});
```

> 💡 **What Is A Worker?**
> 
> A worker runs real JavaScript on a genuinely separate thread letting an expensive computation happen in the background without freezing the main thread. It communicates back through message events rather than sharing memory directly.

---

## 4. Message Passing Between Threads

The main thread and a worker communicate exclusively through postMessage and a message event rather than calling each other's functions directly the way two normal pieces of code would.

![The main thread and a worker communicate through postMessage and message events](../images/js-web-workers-m25/1789586004569-604820777.png)

*Neither side calls the other's functions directly the way normal code would*

```javascript
let { Worker } = require("worker_threads");
let fs = require("fs");
let path = require("path");
let workerCode = `
const { parentPort } = require("worker_threads");
parentPort.on("message", (value) => {
    parentPort.postMessage(value * 2);
});
`;
let workerPath = path.join(__dirname, "doubler.js");
fs.writeFileSync(workerPath, workerCode);
let worker = new Worker(workerPath);
worker.postMessage(21);
worker.on("message", (result) => {
    console.log(result === 42);
    worker.terminate();
    fs.unlinkSync(workerPath);
});
```

---

## 5. No Shared Memory Between Threads

A worker and the main thread never share memory directly since every message passed between them gets copied rather than referenced which avoids a whole category of concurrency bugs.

![The main thread and a worker never share memory directly](../images/js-web-workers-m25/1789586005484-748363294.png)

*Every message between them gets copied rather than referenced*

```javascript
let obj = { count: 1 };
let copy = JSON.parse(JSON.stringify(obj));
copy.count = 2;
console.log(obj.count === 1);
console.log(copy.count === 2);
```

---

## 6. When A Worker Actually Helps Performance

A worker genuinely helps for CPU heavy synchronous work like image processing or a large calculation while offering little benefit for code that's already asynchronous and never blocks anything.

| Task Type | Worker Benefit |
|---|---|
| CPU heavy synchronous work | large real benefit |
| Already asynchronous IO bound code | little to no benefit |

> **Browser Workers Use A Slightly Different API**
> 
> A browser's Worker constructor takes a script URL directly and communicates through the exact same postMessage and message event style Node's worker_threads module also uses.

---

## 7. An Analogy For Workers

A worker behaves like hiring a separate assistant to handle a lengthy task in another room entirely so the person at the front desk can keep helping visitors the whole time.

> 💡 **An Analogy For Workers**
> 
> A worker is like hiring a separate assistant to handle a lengthy task in another room. The person at the front desk keeps helping visitors the whole time instead of disappearing to handle that lengthy task personally.

---

## 8. Terminating A Worker

Calling terminate stops a worker immediately freeing whatever resources it was using which matters for a worker no longer needed after finishing its assigned task.

```javascript
let { Worker } = require("worker_threads");
let fs = require("fs");
let path = require("path");
let workerCode = `
const { parentPort } = require("worker_threads");
parentPort.postMessage("done");
`;
let workerPath = path.join(__dirname, "terminate-demo.js");
fs.writeFileSync(workerPath, workerCode);
let worker = new Worker(workerPath);
worker.on("message", (msg) => {
    console.log(msg === "done");
    worker.terminate().then(() => fs.unlinkSync(workerPath));
});
```

---

## 9. Common Mistakes

- Spinning up a worker for a task too small to justify its real overhead
- Expecting a worker to share memory directly with the main thread
- Forgetting to terminate a worker that's no longer actually needed
- Using a worker for already asynchronous code that never blocked anything

---

## 10. Key Takeaways

- A worker runs real JavaScript on a genuinely separate thread
- This keeps the main thread free instead of freezing during expensive work
- A worker communicates through postMessage and message events only
- The main thread and a worker never share memory directly
- Workers help most with CPU heavy synchronous work rather than IO bound code

