# Synchronous vs Asynchronous

*JavaScript › Asynchronous JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-synchronous-vs-asynchronous

Every topic covered so far in this course has run top to bottom one line finishing completely before the next one even begins.

Real programs constantly need to wait on things outside their own control like a network request or a file being read and asynchronous code is how JavaScript handles that waiting without freezing everything else.

![Synchronous code blocks while asynchronous code doesn't](../images/js-synchronous-vs-asynchronous/1789450295693-263322860.png)

*This distinction shapes almost everything covered in the rest of this module*

---

## 1. What Synchronous Code Means

Synchronous code runs one statement at a time and each statement must finish completely before the next one is even allowed to start.

> 💡 **What Is Synchronous Code?**
> 
> Synchronous code executes in strict order where each line blocks until it fully finishes before the next line runs. Almost every example shown earlier in this course was synchronous since ordinary statements like variable assignments and function calls complete instantly.

```javascript
console.log("first");
console.log("second");
console.log("third");
// always logs first then second then third in that exact order
```

---

## 2. Synchronous Code Blocks The Whole Program

Since JavaScript runs one statement at a time a slow synchronous operation freezes everything else including things like a browser tab responding to a click.

![Each line fully finishes before the next one starts](../images/js-synchronous-vs-asynchronous/1789450296519-57957027.png)

*This is exactly what makes a slow synchronous task so costly*

```javascript
function slowLoop() {
    let total = 0;
    for (let i = 0; i < 1e7; i++) {
        total += i;
    }
    return total;
}
console.log("starting");
console.log(slowLoop()); // nothing else can run until this finishes
console.log("finished");
```

---

## 3. What Asynchronous Code Means

Asynchronous code lets a slow operation start and then run in the background while the rest of the program continues immediately without waiting for it to finish.

![An asynchronous task starts without blocking what follows](../images/js-synchronous-vs-asynchronous/1789450297102-683255898.png)

*Its result arrives later through a callback or a promise*

```javascript
console.log("first");
setTimeout(() => {
    console.log("this runs later");
}, 0);
console.log("second");
// logs first then second then this runs later even with a zero delay
```

---

## 4. JavaScript Is Still Single Threaded

Asynchronous code doesn't mean JavaScript runs two things literally at the same moment since it still has exactly one call stack and only ever executes one piece of code at a time.

![One call stack means one thing runs at a time](../images/js-synchronous-vs-asynchronous/1789450297719-914219772.png)

*Asynchronous behavior is about scheduling not true parallelism*

> **Single Threaded Doesn't Mean Slow**
> 
> JavaScript hands slow work like network requests off to the browser or Node runtime itself so the single thread stays free to keep running other code while that work happens elsewhere.

---

## 5. A Concrete Comparison

Reading a file synchronously freezes the whole program until the disk responds while reading it asynchronously lets the program keep running and only reacts once the data actually arrives.

```javascript
const fs = require("fs");
console.log("before");
fs.readFile(__filename, "utf8", (err, data) => {
    console.log("file read finished asynchronously");
});
console.log("after");
// logs before then after then file read finished asynchronously
```

---

## 6. Why Asynchronous Code Exists

Waiting on a network request or a disk read can take far longer than any ordinary line of code and blocking everything during that wait would make an application feel completely frozen to a user.

- A web server needs to handle other requests while one slow database query is still running
- A browser needs to stay responsive to clicks while a network request is in flight
- A file read from disk can take far longer than any ordinary calculation would

> 💡 **An Analogy For Async Code**
> 
> Asynchronous code is like ordering food at a counter and stepping aside instead of standing frozen at the register until it's ready. You're free to do other things and simply respond the moment your order is finally called.

---

## 7. Common Ways JavaScript Handles Asynchronous Work

This module builds up through several different mechanisms JavaScript provides for asynchronous code starting with plain callbacks before moving on to promises and async await.

| Mechanism | Where It's Covered |
|---|---|
| Callbacks | the very next topic in this module |
| Promises | covered later in this module and again in depth in Module 14 |
| async and await | covered later in this module as a cleaner way to write promise based code |

---

## 8. Ordering Depends On More Than Just Async Or Sync

Two asynchronous tasks don't necessarily finish in the order they were started since one might genuinely take longer than the other regardless of which line scheduled it first.

```javascript
setTimeout(() => console.log("slow task"), 50);
setTimeout(() => console.log("fast task"), 10);
console.log("scheduled both");
// logs scheduled both then fast task then slow task even though slow was scheduled first
```

---

## 9. Common Mistakes

- Assuming asynchronous code runs on a separate thread somewhere
- Expecting a setTimeout with a zero delay to run immediately instead of after synchronous code finishes
- Writing a slow synchronous loop inside code that needs to stay responsive
- Confusing asynchronous scheduling with true parallel execution

---

## 10. Key Takeaways

- Synchronous code runs one statement at a time and each line blocks the next
- Asynchronous code lets a slow task run without blocking the rest of the program
- JavaScript remains single threaded even while running asynchronous code
- Slow work is handed off to the browser or Node runtime rather than blocking the main thread
- This module builds toward promises and async await as cleaner ways to write asynchronous code

