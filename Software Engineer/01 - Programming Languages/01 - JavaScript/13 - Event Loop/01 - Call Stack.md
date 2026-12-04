# Call Stack

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-call-stack

This module shifts from writing asynchronous code to understanding exactly how JavaScript actually runs any code at all under the hood.

The call stack is where that story begins since it's the structure JavaScript uses to keep track of which function is currently running and which functions are waiting for it to finish.

![Calling a function pushes it onto the call stack](../images/js-call-stack/1789450809654-198165925.png)

*Finishing pops it back off again*

---

## 1. What The Call Stack Actually Is

The call stack is a structure JavaScript uses to track function calls where each call adds a new frame on top and finishing that call removes the frame again.

> 💡 **What Is The Call Stack?**
> 
> The call stack is the mechanism JavaScript uses to keep track of function calls in progress. Every time a function is called a new frame is pushed onto the stack and every time a function returns its frame is popped back off.

```javascript
function sayHello() {
    console.log("hello");
}
sayHello(); // pushed onto the stack then popped off once it finishes
```

---

## 2. Watching The Stack Grow With Nested Calls

When one function calls another the new call is pushed on top of the one that called it and this keeps happening as functions call further functions before anything gets popped back off.

![Each nested call adds a new frame on top](../images/js-call-stack/1789450810427-585489114.png)

*Frames are removed in the reverse order they were added*

```javascript
function second() {
    console.log("second is running");
}
function first() {
    console.log("first is running");
    second();
}
function main() {
    console.log("main is running");
    first();
}
main();
```

---

## 3. Last In First Out Ordering

The call stack always removes the most recently added frame first which means the function called last is always the function that finishes and returns first.

![The most recent call is always removed first](../images/js-call-stack/1789450811010-49997886.png)

*This ordering is known as last in first out*

```javascript
function a() { console.log("a starts"); b(); console.log("a ends"); }
function b() { console.log("b starts"); c(); console.log("b ends"); }
function c() { console.log("c starts"); console.log("c ends"); }
a();
// logs a starts, b starts, c starts, c ends, b ends, a ends
```

---

## 4. Stack Overflow

A function that keeps calling itself without ever stopping keeps pushing new frames onto the stack until there's no room left and JavaScript throws a RangeError to stop the program from crashing entirely.

![Endless recursive calls exhaust the stack's available space](../images/js-call-stack/1789450811561-117682997.png)

*JavaScript throws a RangeError once that limit is reached*

```javascript
function recurseForever() {
    return recurseForever();
}
try {
    recurseForever();
} catch (err) {
    console.log(err.name); // RangeError
}
```

---

## 5. Reading A Stack Trace

An Error object's stack property lists the exact chain of function calls active at the moment it was created which directly mirrors the state of the call stack at that instant.

```javascript
function inner() {
    throw new Error("something failed");
}
function outer() {
    inner();
}
try {
    outer();
} catch (err) {
    console.log(err.stack.split("\n")[0]); // Error: something failed
}
```

> 💡 **An Analogy For The Call Stack**
> 
> The call stack is like a stack of plates where the last plate placed on top is always the first one taken off again. Each function call adds a plate and finishing that call removes it before returning to whichever plate sits underneath.

---

## 6. The Call Stack Is Why JavaScript Is Single Threaded

Since there's only one call stack JavaScript can only actively run one function at a time which is the exact reason a long running synchronous function blocks everything else from executing.

```javascript
function slowSyncTask() {
    let total = 0;
    for (let i = 0; i < 1e6; i++) total += i;
    return total;
}
console.log("before");
console.log(slowSyncTask()); // nothing else can run until this call is popped off
console.log("after");
```

---

## 7. The Stack Only Handles Synchronous Work

A callback scheduled with setTimeout doesn't sit on the call stack while it waits since it's handed off elsewhere and only pushed onto the stack once its own turn to run actually arrives.

```javascript
function scheduled() {
    console.log("scheduled callback runs on its own turn");
}
console.log("main line runs and finishes first");
setTimeout(scheduled, 0);
console.log("main line keeps going before the callback ever gets a turn");
```

---

## 8. A Quick Reference Table

| Event | Effect On The Stack |
|---|---|
| A function is called | a new frame is pushed on top |
| A function returns | its frame is popped back off |
| A function throws uncaught | frames are popped off until a catch is found or the stack empties |
| Infinite recursion | the stack fills up and JavaScript throws a RangeError |

---

## 9. Common Mistakes

- Writing recursion without a base case leading to a stack overflow
- Assuming multiple functions can run at the exact same moment
- Forgetting a long synchronous call blocks the stack until it finishes
- Misreading a stack trace's order and assuming it reads top to bottom as oldest first

---

## 10. Key Takeaways

- The call stack tracks which function calls are currently in progress
- Calling a function pushes a new frame while returning pops it back off
- The stack follows last in first out ordering
- Endless recursion eventually exhausts the stack and throws a RangeError
- A single call stack is the reason JavaScript can only run one thing at a time

