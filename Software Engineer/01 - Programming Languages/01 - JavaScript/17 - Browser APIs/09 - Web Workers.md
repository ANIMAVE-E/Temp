# Web Workers

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-web-workers

The event loop module earlier in this course explained JavaScript runs on a single call stack which is exactly why one long synchronous task blocks absolutely everything else.

A Web Worker offers a genuine escape from that limitation since it runs JavaScript on an actual separate background thread rather than sharing the page's own single thread at all.

![A worker runs separate code on its own background thread](../images/js-web-workers/1789454161660-163674921.png)

*This is a genuine escape from JavaScript's single threaded limitation*

---

## 1. What A Web Worker Actually Is

A Web Worker runs a separate JavaScript file on its own background thread completely independent from the main thread running a page's own code.

> 💡 **What Is A Web Worker?**
> 
> A Web Worker is a background thread that runs a separate JavaScript file independently from a page's main thread. It communicates with the main thread only through message passing and has no direct access to the DOM or the main thread's own variables.

---

## 2. A Genuinely Separate Thread

Unlike everything else covered in the event loop module a worker actually runs on its own separate thread which means heavy computation there truly doesn't block the main thread at all.

![A worker runs on a genuinely separate thread](../images/js-web-workers/1789454162438-889764868.png)

*Heavy computation there doesn't block the main thread's own work*

```javascript
// const worker = new Worker("heavy-computation.js");
console.log("a worker runs its file on a genuinely separate background thread");
```

---

## 3. Communicating Through postMessage

The main thread and a worker never share memory directly since all communication happens by sending copies of data back and forth through postMessage and listening with onmessage.

![postMessage and onmessage handle all communication](../images/js-web-workers/1789454163039-896844409.png)

*Data is copied between the two rather than shared directly*

```javascript
// worker.postMessage({ numbers: [1, 2, 3, 4, 5] });
// worker.onmessage = (event) => console.log("result from worker:", event.data);
console.log("postMessage and onmessage together handle all communication with a worker");
```

---

## 4. What A Worker Cannot Access

A worker runs in its own isolated scope with no access to the DOM and no direct access to the main thread's own variables which is a deliberate restriction rather than an oversight.

![A worker is deliberately restricted from the DOM and main thread variables](../images/js-web-workers/1789454163605-818760972.png)

*This isolation is exactly what makes true parallel execution safe*

> **Isolation Is What Makes This Safe**
> 
> Since a worker can't touch the DOM or share variables directly with the main thread there's no risk of two threads modifying the same data simultaneously which is exactly the kind of bug true shared memory concurrency usually introduces.

---

## 5. A Simple Worked Example

A worker file listens for incoming messages with its own onmessage and responds by calling its own postMessage exactly mirroring how the main thread communicates with it.

```javascript
// inside worker.js
// self.onmessage = (event) => {
//     let sum = event.data.numbers.reduce((a, b) => a + b, 0);
//     self.postMessage(sum);
// };
console.log("a worker file listens with its own onmessage and responds with postMessage");
```

> 💡 **An Analogy For Web Workers**
> 
> A Web Worker is like sending a task out to a separate assistant working in another room rather than stopping your own work to do it yourself. You hand over the task and continue your own work until the assistant sends the finished result back.

---

## 6. Terminating A Worker

A worker keeps running indefinitely in the background until terminate is called on it from the main thread or self.close is called from inside the worker itself.

```javascript
// worker.terminate(); // stops the worker from the main thread's side
console.log("terminate stops a worker running in the background from the main thread's side");
```

---

## 7. Handling Errors Inside A Worker

A worker fires its own error event on the main thread when something inside it throws which lets the main thread react to a worker failure without that failure silently disappearing.

```javascript
// worker.addEventListener("error", (event) => console.log("worker failed:", event.message));
console.log("a worker's error event reports a failure back to the main thread");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| new Worker(scriptUrl) | creates a worker running a separate JavaScript file |
| postMessage and onmessage | handle all communication between the two threads |
| No DOM access | a worker cannot read or modify the page directly |
| terminate | stops a running worker from the main thread's side |

---

## 9. Common Mistakes

- Assuming a worker can access the DOM or the main thread's own variables directly
- Forgetting data passed through postMessage is copied rather than shared by reference
- Not terminating a worker that's no longer needed and leaving it running indefinitely
- Reaching for a worker for light work that never justified the overhead of a separate thread

---

## 10. Key Takeaways

- A Web Worker runs a separate JavaScript file on its own background thread
- It communicates with the main thread only through postMessage and onmessage
- A worker has no access to the DOM or the main thread's variables directly
- This isolation is what makes running code in true parallel actually safe
- terminate stops a worker running in the background when it's no longer needed

